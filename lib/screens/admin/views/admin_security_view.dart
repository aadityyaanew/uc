import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';

class AdminSecurityView extends StatelessWidget {
  const AdminSecurityView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Access Control Card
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
                    Icon(Icons.shield_outlined, color: AppColors.ucPurple),
                    SizedBox(width: 8),
                    Text(
                      'Access Control & Security',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Text(
                  '• Admin Gateway: Protected via 9-digit passkey authorization.\n'
                  '• Role System: Real-time user role management (Admin, Service Partner, Customer).\n'
                  '• Partner Verification: Verification status stored in Firestore and synchronized with partners collection.',
                  style: TextStyle(fontSize: 13, height: 1.6, color: AppColors.ucDarkGrey),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Firebase Project Configuration Card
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
                    Icon(Icons.cloud_done_outlined, color: AppColors.ucGreen),
                    SizedBox(width: 8),
                    Text(
                      'Firebase Project & Infrastructure',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Text(
                  '• Project ID: ucapp-68568\n'
                  '• Web App ID: 1:641389628878:web:cc57e39362e5616ecd2f9f\n'
                  '• Android App ID: 1:641389628878:android:37cfb24f58a1dc59cd2f9f\n'
                  '• Backend Engine: Node.js 20 Cloud Functions (`/functions/src/`)\n'
                  '• Deployment Command: `firebase deploy --only functions`',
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
