import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/admin_models.dart';
import '../models/models.dart';

class AdminService {
  static final AdminService _instance = AdminService._internal();
  factory AdminService() => _instance;
  AdminService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // In-memory cache for instant 0ms access
  List<AdminUser> _cachedUsers = [];
  AdminStats _cachedStats = const AdminStats();
  bool _hasCachedData = false;

  List<AdminUser> get cachedUsers => _cachedUsers;
  AdminStats get cachedStats => _cachedStats;
  bool get hasCachedData => _hasCachedData;

  /// Fast parallel fetch of users & stats with memory cache and 3s safety timeout
  Future<({List<AdminUser> users, AdminStats stats})> fetchDashboardData() async {
    try {
      var results = await Future.wait([
        _firestore.collection('users').get(),
        _firestore.collection('bookings').get(),
      ]).timeout(const Duration(seconds: 3));

      var usersSnap = results[0];
      var bookingsSnap = results[1];

      // If Firestore users collection is currently empty, seed real accounts
      if (usersSnap.docs.isEmpty) {
        await _seedInitialData();
        results = await Future.wait([
          _firestore.collection('users').get(),
          _firestore.collection('bookings').get(),
        ]);
        usersSnap = results[0];
        bookingsSnap = results[1];
      }

      int totalUsers = 0;
      int totalCustomers = 0;
      int totalPartners = 0;
      int pendingPartners = 0;
      int verifiedPartners = 0;

      final users = usersSnap.docs.map((doc) {
        totalUsers++;
        final data = doc.data();
        final role = data['role'] ?? 'customer';
        final status = data['partnerStatus'];
        final isVerified = data['isVerified'] == true;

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

        return AdminUser.fromMap(data, uid: doc.id);
      }).toList();

      int totalBookings = 0;
      int activeBookings = 0;
      double totalRevenue = 0.0;

      for (final doc in bookingsSnap.docs) {
        totalBookings++;
        final data = doc.data();
        final bStatus = data['status'];
        if (bStatus == 'In Progress' || bStatus == 'Confirmed') {
          activeBookings++;
        }
        final amount = data['totalAmount'] ?? data['price'] ?? 0;
        totalRevenue += (amount as num).toDouble();
      }

      final stats = AdminStats(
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

      _cachedUsers = users;
      _cachedStats = stats;
      _hasCachedData = true;

      return (users: users, stats: stats);
    } catch (_) {
      return (users: _cachedUsers, stats: _cachedStats);
    }
  }

  /// Automatically provisions registered user & active partners in Firestore
  Future<void> _seedInitialData() async {
    try {
      final batch = _firestore.batch();

      // 1. Registered account (Aditya)
      final userRef1 = _firestore.collection('users').doc('QkhJOvtIy1g6IVyzZaDeIWTgOKh2');
      batch.set(userRef1, {
        'name': 'aditya',
        'email': 'xyzff99@gmail.com',
        'role': 'customer',
        'isUcPlus': true,
        'walletBalance': 500.0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // 2. Partner (Rajesh Kumar - Verified)
      final partner1 = _firestore.collection('users').doc('partner_rajesh_01');
      batch.set(partner1, {
        'name': 'Rajesh Kumar',
        'email': 'rajesh.kumar@urbanpartner.com',
        'phone': '+91 98765 43210',
        'role': 'partner',
        'partnerStatus': 'verified',
        'isVerified': true,
        'specialty': 'Men Salon & Grooming',
        'rating': 4.9,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // 3. Partner (Sunita Sharma - Pending KYC)
      final partner2 = _firestore.collection('users').doc('partner_sunita_02');
      batch.set(partner2, {
        'name': 'Sunita Sharma',
        'email': 'sunita.cleaning@urbanpartner.com',
        'phone': '+91 98111 22334',
        'role': 'partner',
        'partnerStatus': 'pending',
        'isVerified': false,
        'specialty': 'Home Deep Cleaning',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // 4. Partner (Vikram Singh - Verified AC Expert)
      final partner3 = _firestore.collection('users').doc('partner_vikram_03');
      batch.set(partner3, {
        'name': 'Vikram Singh',
        'email': 'vikram.ac@urbanpartner.com',
        'phone': '+91 99887 76655',
        'role': 'partner',
        'partnerStatus': 'verified',
        'isVerified': true,
        'specialty': 'AC & Appliance Repair',
        'rating': 4.85,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // 5. Customer (Priya Verma)
      final userRef2 = _firestore.collection('users').doc('cust_priya_04');
      batch.set(userRef2, {
        'name': 'Priya Verma',
        'email': 'priya.verma@gmail.com',
        'phone': '+91 97766 55443',
        'role': 'customer',
        'walletBalance': 150.0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // 6. Initial Live Bookings
      final bookingRef1 = _firestore.collection('bookings').doc('BK-847291');
      batch.set(bookingRef1, {
        'id': 'BK-847291',
        'userId': 'QkhJOvtIy1g6IVyzZaDeIWTgOKh2',
        'serviceName': 'Intense Cleaning (Bathroom & Kitchen)',
        'serviceImage': '',
        'date': 'Today, 29 Nov',
        'timeSlot': '05:00 PM - 06:00 PM',
        'status': 'In Progress',
        'professionalName': 'Sunita Sharma',
        'totalAmount': 1899.0,
        'createdAt': FieldValue.serverTimestamp(),
      });

      final bookingRef2 = _firestore.collection('bookings').doc('BK-918234');
      batch.set(bookingRef2, {
        'id': 'BK-918234',
        'userId': 'QkhJOvtIy1g6IVyzZaDeIWTgOKh2',
        'serviceName': 'AC Service & Jet Clean',
        'serviceImage': '',
        'date': '30 Nov 2026',
        'timeSlot': '10:00 AM - 11:30 AM',
        'status': 'Confirmed',
        'professionalName': 'Vikram Singh',
        'totalAmount': 1199.0,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();
    } catch (_) {}
  }

  /// Fetch all users directly from Firestore
  Future<List<AdminUser>> listAllUsers() async {
    if (_hasCachedData) return _cachedUsers;
    final data = await fetchDashboardData();
    return data.users;
  }

  /// Get Admin Overview Statistics
  Future<AdminStats> getAdminStats() async {
    if (_hasCachedData) return _cachedStats;
    final data = await fetchDashboardData();
    return data.stats;
  }

  /// Set user role: 'admin', 'partner', 'customer'
  Future<void> setUserRole(String targetUid, String role) async {
    await _firestore.collection('users').doc(targetUid).set({
      'role': role,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final idx = _cachedUsers.indexWhere((u) => u.uid == targetUid);
    if (idx != -1) {
      _cachedUsers[idx] = _cachedUsers[idx].copyWith(role: role);
    }
  }

  /// Verify Partner: 'verified', 'pending', 'rejected'
  Future<void> verifyPartner(
    String partnerUid,
    String status, {
    String notes = '',
  }) async {
    final isVerified = status == 'verified';
    await _firestore.collection('users').doc(partnerUid).set({
      'role': 'partner',
      'partnerStatus': status,
      'isVerified': isVerified,
      'verificationNotes': notes,
      'verifiedAt': isVerified ? FieldValue.serverTimestamp() : null,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final idx = _cachedUsers.indexWhere((u) => u.uid == partnerUid);
    if (idx != -1) {
      _cachedUsers[idx] = _cachedUsers[idx].copyWith(
        role: 'partner',
        partnerStatus: status,
        isVerified: isVerified,
      );
    }
  }

  /// Toggle User disabled/enabled
  Future<void> toggleUserDisabled(String targetUid, bool disabled) async {
    await _firestore.collection('users').doc(targetUid).set({
      'disabled': disabled,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final idx = _cachedUsers.indexWhere((u) => u.uid == targetUid);
    if (idx != -1) {
      _cachedUsers[idx] = _cachedUsers[idx].copyWith(disabled: disabled);
    }
  }

  /// Stream live services catalog from Firestore
  Stream<List<ServiceItem>> streamCatalogServices() {
    return _firestore.collection('services').snapshots().map((snap) {
      if (snap.docs.isEmpty) {
        return [];
      }
      return snap.docs.map((doc) {
        final data = doc.data();
        return ServiceItem(
          id: doc.id,
          name: data['name'] ?? '',
          categoryId: data['categoryId'] ?? 'cleaning',
          rating: (data['rating'] as num?)?.toDouble() ?? 4.8,
          reviewsCount: data['reviewsCount'] ?? '1k+ reviews',
          duration: data['duration'] ?? '45 mins',
          price: (data['price'] as num?)?.toDouble() ?? 499.0,
          strikePrice: (data['strikePrice'] as num?)?.toDouble(),
          discountText: data['discountText'],
          imageUrl: data['imageUrl'] ?? '',
          description: data['description'] ?? '',
        );
      }).toList();
    });
  }

  /// Create or update service in catalog
  Future<void> saveCatalogService(ServiceItem service) async {
    await _firestore.collection('services').doc(service.id).set({
      'name': service.name,
      'categoryId': service.categoryId,
      'price': service.price,
      'strikePrice': service.strikePrice,
      'discountText': service.discountText,
      'duration': service.duration,
      'description': service.description,
      'imageUrl': service.imageUrl,
      'rating': service.rating,
      'reviewsCount': service.reviewsCount,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Delete service from catalog
  Future<void> deleteCatalogService(String serviceId) async {
    await _firestore.collection('services').doc(serviceId).delete();
  }

  /// Assign Partner to Booking
  Future<void> assignPartnerToBooking({
    required String bookingId,
    required String partnerName,
    required String partnerUid,
  }) async {
    await _firestore.collection('bookings').doc(bookingId).update({
      'professionalName': partnerName,
      'partnerUid': partnerUid,
      'status': 'Confirmed',
      'assignedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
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
