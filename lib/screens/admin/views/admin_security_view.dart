import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';

class AdminSecurityView extends StatelessWidget {
  final VoidCallback onClaimAdmin;

  const AdminSecurityView({
    super.key,
    required this.onClaimAdmin,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.ucBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.security, color: AppColors.ucPurple),
                    SizedBox(width: 8),
                    Text(
                      'Admin Bootstrap & Secret Key',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'The Node.js backend (`functions/src/admin/auth-claims.js`) protects role elevation with `BOOTSTRAP_SECRET`:\n'
                  'Key: `uc_admin_secure_2026`\n'
                  'Calling `bootstrapAdmin` writes custom claim `{ role: "admin" }` to Firebase Auth token.',
                  style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.ucDarkGrey),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: onClaimAdmin,
                  icon: const Icon(Icons.key, size: 16),
                  label: const Text('Re-Claim / Verify Admin Token'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.ucPurple,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.ucBorder),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.cloud_done, color: AppColors.ucGreen),
                    SizedBox(width: 8),
                    Text(
                      'Firebase Project & Configuration',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Text(
                  '• Project ID: ucapp-68568\n'
                  '• Web App ID: 1:641389628878:web:cc57e39362e5616ecd2f9f\n'
                  '• Node Runtime: Node.js 20 (Cloud Functions v2 modular src)\n'
                  '• Firestore Security: Authenticated Admin rule checks `request.auth.token.role == "admin"`',
                  style: TextStyle(fontSize: 13, height: 1.6, color: AppColors.ucDarkGrey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
