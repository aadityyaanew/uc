import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../constants/app_colors.dart';
import '../services/firebase_service.dart';
import '../state/app_state.dart';

class AuthModal extends StatefulWidget {
  final AppState state;

  const AuthModal({super.key, required this.state});

  static void show(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AuthModal(state: state),
    );
  }

  @override
  State<AuthModal> createState() => _AuthModalState();
}

class _AuthModalState extends State<AuthModal> {
  // Steps: 0 = Enter Phone, 1 = Enter OTP
  int _step = 0;
  bool _isLoading = false;
  String? _verificationId;
  String? _errorMessage;

  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  String _formatPhoneNumber(String raw) {
    var clean = raw.replaceAll(RegExp(r'\s+'), '');
    if (!clean.startsWith('+')) {
      if (clean.length == 10) {
        clean = '+91$clean'; // Default to +91 India if 10-digit number
      } else {
        clean = '+$clean';
      }
    }
    return clean;
  }

  Future<void> _handleSendOtp() async {
    final rawPhone = _phoneController.text.trim();
    if (rawPhone.isEmpty || rawPhone.length < 10) {
      setState(() => _errorMessage = 'Please enter a valid 10-digit mobile number.');
      return;
    }

    final formattedPhone = _formatPhoneNumber(rawPhone);

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final fb = FirebaseService();
      await fb.verifyPhoneNumber(
        phoneNumber: formattedPhone,
        onVerificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-resolution (on Android devices with SMS retriever)
          try {
            final userCred = await fb.auth.signInWithCredential(credential);
            if (userCred.user != null) {
              _completeSignIn(userCred.user!);
            }
          } catch (e) {
            debugPrint('Auto verification error: $e');
          }
        },
        onVerificationFailed: (FirebaseAuthException e) {
          setState(() {
            _isLoading = false;
            _errorMessage = _getReadableAuthError(e.code, e.message);
          });
        },
        onCodeSent: (String verificationId, int? resendToken) {
          setState(() {
            _isLoading = false;
            _verificationId = verificationId;
            _step = 1; // Move to OTP entry
          });
        },
        onCodeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to send OTP: ${e.toString()}';
      });
    }
  }

  Future<void> _handleVerifyOtp() async {
    final otp = _otpController.text.trim();
    if (otp.length < 6) {
      setState(() => _errorMessage = 'Please enter the 6-digit OTP sent to your phone.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final fb = FirebaseService();
      final displayName = _nameController.text.trim().isNotEmpty
          ? _nameController.text.trim()
          : 'Urban Customer';

      final userCred = await fb.signInWithOtp(
        verificationId: _verificationId ?? '',
        smsCode: otp,
        displayName: displayName,
      );

      if (userCred.user != null) {
        _completeSignIn(userCred.user!);
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = _getReadableAuthError(e.code, e.message);
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Verification failed: ${e.toString()}';
      });
    }
  }

  void _completeSignIn(User user) {
    widget.state.setCurrentUser(
      name: user.displayName ?? _nameController.text.trim().ifEmpty('Urban Customer'),
      uid: user.uid,
      phone: user.phoneNumber ?? _phoneController.text,
      email: user.email ?? '',
    );

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Logged in successfully with phone!'),
          backgroundColor: AppColors.ucGreen,
        ),
      );
    }
  }

  String _getReadableAuthError(String code, String? message) {
    switch (code) {
      case 'configuration-not-found':
        return 'Phone authentication is not enabled in your Firebase Console. Please enable the "Phone" sign-in provider.';
      case 'invalid-phone-number':
        return 'The provided phone number is not valid. Include country code (e.g. +91).';
      case 'quota-exceeded':
        return 'SMS quota exceeded for this project. Please try again later or add test numbers in Firebase.';
      case 'invalid-verification-code':
        return 'The entered OTP is incorrect. Please verify and try again.';
      case 'session-expired':
        return 'The OTP has expired. Please tap resend to request a new code.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a few minutes before trying again.';
      default:
        return message ?? 'Authentication error ($code)';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        top: 24,
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.ucPurpleLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.phone_iphone, color: AppColors.ucPurple, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _step == 0 ? 'Sign In / Register' : 'Enter Verification Code',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ucBlack,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.ucMediumGrey),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _step == 0
                  ? 'Enter your mobile number to receive an OTP via SMS.'
                  : 'Enter the 6-digit OTP sent to ${_formatPhoneNumber(_phoneController.text)}',
              style: const TextStyle(fontSize: 13, color: AppColors.ucMediumGrey),
            ),
            const SizedBox(height: 20),

            if (_errorMessage != null)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, size: 18, color: Colors.red.shade700),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(fontSize: 12, color: Colors.red.shade900),
                      ),
                    ),
                  ],
                ),
              ),

            // Step 0: Mobile Number (+ optional name)
            if (_step == 0) ...[
              const Text(
                'Full Name (Optional)',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ucBlack),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: 'e.g. Ankit Sharma',
                  prefixIcon: const Icon(Icons.person_outline, size: 20, color: AppColors.ucMediumGrey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.ucBorder),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Mobile Number',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ucBlack),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                autofocus: true,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                ],
                decoration: InputDecoration(
                  hintText: '98765 43210',
                  prefixIcon: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    margin: const EdgeInsets.only(right: 8),
                    decoration: const BoxDecoration(
                      border: Border(right: BorderSide(color: AppColors.ucBorder)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '🇮🇳 +91',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ucBlack,
                          ),
                        ),
                      ],
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.ucBorder),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSendOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.ucPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          'Send OTP',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                ),
              ),
            ] else ...[
              // Step 1: OTP Input
              const Text(
                '6-Digit OTP',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ucBlack),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                autofocus: true,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: const TextStyle(fontSize: 20, letterSpacing: 8, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  counterText: '',
                  hintText: '••••••',
                  hintStyle: const TextStyle(letterSpacing: 8, color: AppColors.ucMediumGrey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.ucBorder),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: _isLoading ? null : () => setState(() => _step = 0),
                    icon: const Icon(Icons.arrow_back, size: 16),
                    label: const Text('Edit Number'),
                    style: TextButton.styleFrom(foregroundColor: AppColors.ucBlack),
                  ),
                  TextButton(
                    onPressed: _isLoading ? null : _handleSendOtp,
                    child: const Text('Resend OTP', style: TextStyle(color: AppColors.ucPurple, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleVerifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.ucPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          'Verify & Continue',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Center(
              child: Text(
                'By continuing, you agree to our Terms & Privacy Policy.',
                style: TextStyle(fontSize: 11, color: AppColors.ucMediumGrey),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension StringExtension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
