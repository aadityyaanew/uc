import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';

class AdminTopbar extends StatelessWidget {
  final int selectedIndex;
  final bool isAdmin;
  final bool isDesktop;
  final VoidCallback onOpenDrawer;
  final VoidCallback onClaimAdmin;
  final VoidCallback onRefresh;

  const AdminTopbar({
    super.key,
    required this.selectedIndex,
    required this.isAdmin,
    required this.isDesktop,
    required this.onOpenDrawer,
    required this.onClaimAdmin,
    required this.onRefresh,
  });

  static const List<String> titles = [
    'Overview & Platform Metrics',
    'Users & Customers Management',
    'Service Partners & KYC Verification',
    'Live Bookings Dispatcher',
    'Service Catalog & Pricing',
    'Security & Node.js Cloud Functions',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.ucBorder)),
      ),
      child: Row(
        children: [
          if (!isDesktop) ...[
            IconButton(
              icon: const Icon(Icons.menu, color: AppColors.ucDarkGrey),
              onPressed: onOpenDrawer,
            ),
            const SizedBox(width: 8),
          ],
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titles[selectedIndex],
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ucBlack,
                ),
              ),
              const Text(
                'Urban Company Operations Console',
                style: TextStyle(fontSize: 11, color: AppColors.ucMediumGrey),
              ),
            ],
          ),
          const Spacer(),
          if (!isAdmin)
            ElevatedButton.icon(
              onPressed: onClaimAdmin,
              icon: const Icon(Icons.key, size: 15),
              label: const Text('Claim Admin Role'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.ucPurple,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          const SizedBox(width: 12),
          IconButton(
            tooltip: 'Refresh All Data',
            icon: const Icon(Icons.refresh_rounded, color: AppColors.ucDarkGrey),
            onPressed: onRefresh,
          ),
        ],
      ),
    );
  }
}
