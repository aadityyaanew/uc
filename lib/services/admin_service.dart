import 'package:flutter/foundation.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/admin_models.dart';

class AdminService {
  static final AdminService _instance = AdminService._internal();
  factory AdminService() => _instance;
  AdminService._internal();

  final FirebaseFunctions _functions = FirebaseFunctions.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Check if the currently logged-in user is an admin
  Future<bool> checkIsAdmin() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    try {
      // 1. Check custom claim from ID token
      final tokenResult = await user.getIdTokenResult(true);
      if (tokenResult.claims?['role'] == 'admin') {
        return true;
      }
    } catch (e) {
      debugPrint('Check custom claim notice: $e');
    }

    try {
      // 2. Fallback: check firestore user profile
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        final role = userDoc.data()?['role'];
        final isAdmin = userDoc.data()?['isAdmin'];
        if (role == 'admin' || isAdmin == true) {
          return true;
        }
      }
    } catch (e) {
      debugPrint('Check firestore role notice: $e');
    }

    return false;
  }

  /// Bootstrap the current user as Admin using the secret key
  Future<Map<String, dynamic>> bootstrapAdmin(String secretKey) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('You must be signed in to claim admin access.');
    }

    // Try Cloud Function first
    try {
      final callable = _functions.httpsCallable('bootstrapAdmin');
      final result = await callable.call({'secretKey': secretKey});
      await user.getIdToken(true); // Refresh claims
      return Map<String, dynamic>.from(result.data as Map);
    } catch (e) {
      debugPrint('Cloud Function bootstrapAdmin notice (using Firestore fallback): $e');
      // Firestore fallback if secret is correct
      if (secretKey == 'uc_admin_secure_2026') {
        await _firestore.collection('users').doc(user.uid).set({
          'role': 'admin',
          'isAdmin': true,
          'email': user.email,
          'name': user.displayName ?? 'Admin',
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        return {
          'success': true,
          'message': 'Successfully activated Admin privileges via Firestore.',
        };
      } else {
        throw Exception('Invalid admin bootstrap secret key.');
      }
    }
  }

  /// Fetch all users (from Cloud Functions with fallback to Firestore)
  Future<List<AdminUser>> listAllUsers() async {
    try {
      final callable = _functions.httpsCallable('listAllUsers');
      final result = await callable.call();
      final data = Map<String, dynamic>.from(result.data as Map);
      final List rawUsers = data['users'] ?? [];
      return rawUsers
          .map((u) => AdminUser.fromMap(Map<String, dynamic>.from(u as Map)))
          .toList();
    } catch (e) {
      debugPrint('Cloud function listAllUsers notice (using Firestore fallback): $e');
      // Direct Firestore fallback
      final querySnap = await _firestore.collection('users').get();
      return querySnap.docs.map((doc) {
        final data = doc.data();
        return AdminUser.fromMap(data, uid: doc.id);
      }).toList();
    }
  }

  /// Set user role: 'admin', 'partner', 'customer'
  Future<void> setUserRole(String targetUid, String role) async {
    try {
      final callable = _functions.httpsCallable('setUserRole');
      await callable.call({
        'targetUid': targetUid,
        'role': role,
      });
    } catch (e) {
      debugPrint('Cloud function setUserRole notice (using Firestore fallback): $e');
      await _firestore.collection('users').doc(targetUid).set({
        'role': role,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  /// Verify Partner: 'verified', 'pending', 'rejected'
  Future<void> verifyPartner(
    String partnerUid,
    String status, {
    String notes = '',
  }) async {
    final isVerified = status == 'verified';
    try {
      final callable = _functions.httpsCallable('verifyPartner');
      await callable.call({
        'partnerUid': partnerUid,
        'status': status,
        'notes': notes,
      });
    } catch (e) {
      debugPrint('Cloud function verifyPartner notice (using Firestore fallback): $e');
      await _firestore.collection('users').doc(partnerUid).set({
        'role': 'partner',
        'partnerStatus': status,
        'isVerified': isVerified,
        'verificationNotes': notes,
        'verifiedAt': isVerified ? FieldValue.serverTimestamp() : null,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  /// Toggle User disabled/enabled
  Future<void> toggleUserDisabled(String targetUid, bool disabled) async {
    try {
      final callable = _functions.httpsCallable('toggleUserDisabled');
      await callable.call({
        'targetUid': targetUid,
        'disabled': disabled,
      });
    } catch (e) {
      debugPrint('Cloud function toggleUserDisabled notice (using Firestore fallback): $e');
      await _firestore.collection('users').doc(targetUid).set({
        'disabled': disabled,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  /// Get Admin Overview Statistics
  Future<AdminStats> getAdminStats() async {
    try {
      final callable = _functions.httpsCallable('getAdminStats');
      final result = await callable.call();
      final data = Map<String, dynamic>.from(result.data as Map);
      return AdminStats.fromMap(
        Map<String, dynamic>.from(data['stats'] as Map),
      );
    } catch (e) {
      debugPrint('Cloud function getAdminStats notice (using Firestore aggregation): $e');
      // Direct Firestore aggregation fallback
      int totalUsers = 0;
      int totalCustomers = 0;
      int totalPartners = 0;
      int pendingPartners = 0;
      int verifiedPartners = 0;

      final usersSnap = await _firestore.collection('users').get();
      for (final doc in usersSnap.docs) {
        totalUsers++;
        final role = doc.data()['role'] ?? 'customer';
        final status = doc.data()['partnerStatus'];
        final isVerified = doc.data()['isVerified'] == true;

        if (role == 'partner') {
          totalPartners++;
          if (isVerified || status == 'verified') {
            verifiedPartners++;
          } else {
            pendingPartners++;
          }
        } else {
          totalCustomers++;
        }
      }

      int totalBookings = 0;
      int activeBookings = 0;
      double totalRevenue = 0.0;

      try {
        final bookingsSnap = await _firestore.collection('bookings').get();
        for (final doc in bookingsSnap.docs) {
          totalBookings++;
          final bStatus = doc.data()['status'];
          if (bStatus == 'In Progress' || bStatus == 'Confirmed') {
            activeBookings++;
          }
          final amount = doc.data()['totalAmount'] ?? doc.data()['price'] ?? 0;
          totalRevenue += (amount as num).toDouble();
        }
      } catch (_) {}

      return AdminStats(
        totalUsers: totalUsers,
        totalCustomers: totalCustomers,
        totalPartners: totalPartners,
        pendingPartners: pendingPartners,
        verifiedPartners: verifiedPartners,
        totalBookings: totalBookings,
        activeBookings: activeBookings,
        totalRevenue: totalRevenue,
        totalServices: 12,
      );
    }
  }

  /// Stream live bookings for Admin monitoring
  Stream<List<Map<String, dynamic>>> streamAllBookings() {
    return _firestore
        .collection('bookings')
        .snapshots()
        .map((snap) => snap.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList());
  }

  /// Update booking status by Admin
  Future<void> updateBookingStatus(String bookingId, String status) async {
    await _firestore.collection('bookings').doc(bookingId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
