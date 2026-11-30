import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../firebase_options.dart';
import '../models/models.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  static bool _initialized = false;
  static bool get isInitialized => _initialized;

  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;

  FirebaseAuth get auth => _auth ?? FirebaseAuth.instance;
  FirebaseFirestore get firestore => _firestore ?? FirebaseFirestore.instance;

  /// Initialize Firebase app
  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _initialized = true;
      debugPrint('Firebase successfully initialized for project ucapp-23326.');
    } catch (e) {
      debugPrint('Firebase initialization notice: $e');
      // If already initialized or mock keys
      try {
        if (Firebase.apps.isNotEmpty) {
          _initialized = true;
        }
      } catch (_) {}
    }
  }

  // ---------------- AUTHENTICATION ---------------- //

  User? get currentUser {
    if (!_initialized) return null;
    try {
      return auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  Stream<User?> get authStateChanges {
    if (!_initialized) return const Stream.empty();
    try {
      return auth.authStateChanges();
    } catch (_) {
      return const Stream.empty();
    }
  }

  /// Send OTP to Phone Number (supports Web via RecaptchaVerifier and Android/iOS natively)
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required void Function(PhoneAuthCredential credential) onVerificationCompleted,
    required void Function(FirebaseAuthException exception) onVerificationFailed,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String verificationId) onCodeAutoRetrievalTimeout,
  }) async {
    if (!_initialized) throw Exception('Firebase is not initialized.');
    try {
      if (kIsWeb) {
        final confirmationResult = await auth.signInWithPhoneNumber(phoneNumber);
        _webConfirmationResult = confirmationResult;
        onCodeSent(confirmationResult.verificationId, null);
      } else {
        await auth.verifyPhoneNumber(
          phoneNumber: phoneNumber,
          verificationCompleted: onVerificationCompleted,
          verificationFailed: onVerificationFailed,
          codeSent: onCodeSent,
          codeAutoRetrievalTimeout: onCodeAutoRetrievalTimeout,
        );
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('verifyPhoneNumber error: ${e.code} - ${e.message}');
      onVerificationFailed(e);
    } catch (e) {
      debugPrint('verifyPhoneNumber general error: $e');
      onVerificationFailed(
        FirebaseAuthException(code: 'unknown', message: e.toString()),
      );
    }
  }

  /// Sign In with Web Confirmation Result
  ConfirmationResult? _webConfirmationResult;
  void setWebConfirmationResult(ConfirmationResult result) {
    _webConfirmationResult = result;
  }

  /// Sign in with SMS code
  Future<UserCredential> signInWithOtp({
    required String verificationId,
    required String smsCode,
    String? displayName,
  }) async {
    if (!_initialized) throw Exception('Firebase is not initialized.');
    try {
      UserCredential credential;
      if (kIsWeb && _webConfirmationResult != null) {
        credential = await _webConfirmationResult!.confirm(smsCode.trim());
      } else {
        final phoneCredential = PhoneAuthProvider.credential(
          verificationId: verificationId,
          smsCode: smsCode.trim(),
        );
        credential = await auth.signInWithCredential(phoneCredential);
      }

      if (credential.user != null) {
        final existingProfile = await getUserProfile(credential.user!.uid);
        final name = displayName ?? existingProfile?['name'] ?? 'Urban Customer';
        await saveUserProfile(
          uid: credential.user!.uid,
          data: {
            'phone': credential.user!.phoneNumber,
            'name': name,
            'role': existingProfile?['role'] ?? 'customer',
            'lastSignInAt': FieldValue.serverTimestamp(),
            if (existingProfile == null) 'createdAt': FieldValue.serverTimestamp(),
            if (existingProfile == null) 'walletBalance': 100.0,
          },
        );
      }
      return credential;
    } on FirebaseAuthException catch (e) {
      debugPrint('signInWithOtp error: ${e.code} - ${e.message}');
      rethrow;
    }
  }

  /// Sign Up with Email and Password
  Future<UserCredential?> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    if (!_initialized) throw Exception('Firebase is not initialized.');
    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (credential.user != null) {
        await credential.user!.updateDisplayName(displayName);
        // Save initial user profile in Firestore
        await saveUserProfile(
          uid: credential.user!.uid,
          data: {
            'name': displayName,
            'email': email.trim(),
            'role': 'customer',
            'createdAt': FieldValue.serverTimestamp(),
            'isUcPlus': false,
            'walletBalance': 100.0,
          },
        );
      }
      return credential;
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException during sign up: ${e.code} - ${e.message}');
      rethrow;
    }
  }

  /// Sign In with Email and Password
  Future<UserCredential?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (!_initialized) throw Exception('Firebase is not initialized.');
    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (credential.user != null) {
        await saveUserProfile(
          uid: credential.user!.uid,
          data: {
            'name': credential.user!.displayName ?? email.split('@')[0],
            'email': email.trim(),
            'role': 'customer',
            'lastSignInAt': FieldValue.serverTimestamp(),
          },
        );
      }
      return credential;
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException during sign in: ${e.code} - ${e.message}');
      rethrow;
    }
  }

  /// Sign Out
  Future<void> signOut() async {
    if (!_initialized) return;
    try {
      await auth.signOut();
    } catch (e) {
      debugPrint('Sign out error: $e');
    }
  }

  // ---------------- FIRESTORE USER PROFILE ---------------- //

  Future<void> saveUserProfile({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    if (!_initialized) return;
    try {
      await firestore.collection('users').doc(uid).set(
            data,
            SetOptions(merge: true),
          );
    } catch (e) {
      debugPrint('Firestore saveUserProfile error: $e');
    }
  }

  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    if (!_initialized) return null;
    try {
      final doc = await firestore.collection('users').doc(uid).get();
      return doc.data();
    } catch (e) {
      debugPrint('Firestore getUserProfile error: $e');
      return null;
    }
  }

  // ---------------- FIRESTORE BOOKINGS ---------------- //

  /// Save booking to Firestore
  Future<void> saveBookingToFirestore(BookingItem booking, String? userId) async {
    if (!_initialized) return;
    try {
      await firestore.collection('bookings').doc(booking.id).set({
        'id': booking.id,
        'userId': userId ?? 'guest',
        'serviceId': booking.service.id,
        'serviceName': booking.service.name,
        'serviceImage': booking.service.imageUrl,
        'date': booking.date,
        'timeSlot': booking.timeSlot,
        'status': booking.status,
        'professionalName': booking.professionalName,
        'totalAmount': booking.totalAmount,
        'createdAt': FieldValue.serverTimestamp(),
      });
      debugPrint('Booking ${booking.id} synced to Firestore.');
    } catch (e) {
      debugPrint('Firestore saveBooking error: $e');
    }
  }

  /// Stream real-time bookings for the active user
  Stream<List<BookingItem>> streamUserBookings(String userId) {
    if (!_initialized) return const Stream.empty();
    try {
      return firestore
          .collection('bookings')
          .where('userId', isEqualTo: userId)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          final service = ServiceItem(
            id: data['serviceId'] ?? '',
            name: data['serviceName'] ?? 'Service',
            categoryId: 'general',
            rating: 4.8,
            reviewsCount: '10K',
            duration: '45 MINS',
            price: (data['totalAmount'] as num?)?.toDouble() ?? 0.0,
            imageUrl: data['serviceImage'] ?? '',
          );
          return BookingItem(
            id: doc.id,
            service: service,
            date: data['date'] ?? '',
            timeSlot: data['timeSlot'] ?? '',
            status: data['status'] ?? 'Confirmed',
            professionalName: data['professionalName'] ?? 'Assigned Partner',
            totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0.0,
          );
        }).toList();
      });
    } catch (e) {
      debugPrint('Firestore streamUserBookings error: $e');
      return const Stream.empty();
    }
  }
}
