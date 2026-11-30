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
      backgroundColor: const Color(0xFFF6F8FA),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 440),
            padding: const EdgeInsets.all(36),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.ucBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.ucPurpleLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.admin_panel_settings,
                        color: AppColors.ucPurple,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Urban Console',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                            color: AppColors.ucBlack,
                          ),
                        ),
                        Text(
                          'Administrative Control Center',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.ucMediumGrey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                if (_errorMessage != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                            style: TextStyle(fontSize: 13, color: Colors.red.shade900),
                          ),
                        ),
                      ],
                    ),
                  ),

                const Text(
                  'Security Passkey',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ucBlack,
                  ),
                ),
                const SizedBox(height: 8),

                TextField(
                  controller: _passkeyController,
                  obscureText: _obscurePasskey,
                  autofocus: true,
                  onSubmitted: (_) => _handleLogin(),
                  style: const TextStyle(
                    fontSize: 18,
                    letterSpacing: 4,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter 9-digit passkey',
                    hintStyle: const TextStyle(letterSpacing: 0, fontSize: 14, color: AppColors.ucMediumGrey),
                    prefixIcon: const Icon(Icons.key, size: 20, color: AppColors.ucPurple),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePasskey ? Icons.visibility_off : Icons.visibility,
                        size: 20,
                        color: AppColors.ucMediumGrey,
                      ),
                      onPressed: () {
                        setState(() => _obscurePasskey = !_obscurePasskey);
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.ucBorder),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.ucPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Unlock Admin Console',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Center(
                  child: TextButton.icon(
                    onPressed: widget.onBackToApp,
                    icon: const Icon(Icons.arrow_back, size: 14),
                    label: const Text('Back to Urban Company'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.ucMediumGrey,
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
