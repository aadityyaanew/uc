import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

class AdminLoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  final VoidCallback onBackToApp;

  const AdminLoginScreen({
    super.key,
    required this.onLoginSuccess,
    required this.onBackToApp,
  });

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final TextEditingController _passkeyController = TextEditingController();

  bool _obscurePasskey = true;
  String? _errorMessage;

  static const String correctPasskey = '987654321';

  @override
  void dispose() {
    _passkeyController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final entered = _passkeyController.text.trim();
    if (entered.isEmpty) {
      setState(() => _errorMessage = 'Please enter your administrative passkey.');
      return;
    }

    if (entered != correctPasskey) {
      setState(() {
        _errorMessage = 'Invalid passkey. Access denied.';
      });
      return;
    }

    widget.onLoginSuccess();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA), // Clean bright enterprise canvas
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 440),
            padding: const EdgeInsets.all(36),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.ucBorder, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Clean Brand Icon
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.ucPurpleLight,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFDCEBC3), width: 1.5),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings_rounded,
                    color: AppColors.ucPurple,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 20),

                // Title & Subtitle
                const Text(
                  'Urban Company',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ucBlack,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.ucPurpleLight,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'PORTAL ACCESS • SECURE GATEWAY',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ucPurple,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Enter the authorized admin passkey to access operational metrics, KYC verifications, and user dispatcher controls.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.ucMediumGrey,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),

                // Passkey Input Field
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ADMIN PASSKEY',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ucDarkGrey,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _passkeyController,
                      obscureText: _obscurePasskey,
                      style: const TextStyle(
                        color: AppColors.ucBlack,
                        fontSize: 16,
                        letterSpacing: 2.0,
                        fontWeight: FontWeight.w700,
                      ),
                      onSubmitted: (_) => _handleLogin(),
                      decoration: InputDecoration(
                        hintText: 'Enter 9-digit passkey',
                        hintStyle: TextStyle(
                          color: Colors.grey.shade400,
                          letterSpacing: 0.5,
                          fontSize: 14,
                          fontWeight: FontWeight.normal,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF9FAFB),
                        prefixIcon: const Icon(Icons.key_rounded, color: AppColors.ucPurple, size: 20),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePasskey ? Icons.visibility_off : Icons.visibility,
                            color: AppColors.ucMediumGrey,
                            size: 20,
                          ),
                          onPressed: () => setState(() => _obscurePasskey = !_obscurePasskey),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.ucBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.ucBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.ucPurple, width: 1.5),
                        ),
                      ),
                    ),
                  ],
                ),

                // Error Message
                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red.shade700, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(color: Colors.red.shade800, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.ucPurple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _handleLogin,
                    child: const Text(
                      'Authorize & Enter Console',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Return to App
                TextButton.icon(
                  onPressed: widget.onBackToApp,
                  icon: const Icon(Icons.arrow_back, size: 16, color: AppColors.ucMediumGrey),
                  label: const Text(
                    'Return to Customer App',
                    style: TextStyle(
                      color: AppColors.ucMediumGrey,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
