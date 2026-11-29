import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../constants/app_colors.dart';
import '../../../models/admin_models.dart';

class AdminOverviewView extends StatelessWidget {
  final AdminStats stats;
  final ValueChanged<int> onNavigate;

  const AdminOverviewView({
    super.key,
    required this.stats,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _metricCard(
                title: 'Total Registered Users',
                value: '${stats.totalUsers}',
                subtitle: '${stats.totalCustomers} Customers',
                icon: Icons.people_alt_outlined,
                accentColor: const Color(0xFF2563EB),
              ),
              _metricCard(
                title: 'Verified Partners',
                value: '${stats.verifiedPartners}',
                subtitle: '${stats.pendingPartners} Pending Approval',
                icon: Icons.handshake_outlined,
                accentColor: AppColors.ucGreen,
                badge: stats.pendingPartners > 0 ? '${stats.pendingPartners} KYC Pending' : null,
              ),
              _metricCard(
                title: 'Total Bookings',
                value: '${stats.totalBookings}',
                subtitle: '${stats.activeBookings} in progress',
                icon: Icons.assignment_outlined,
                accentColor: const Color(0xFF7C3AED),
              ),
              _metricCard(
                title: 'Platform Volume',
                value: '₹${NumberFormat('#,##,###').format(stats.totalRevenue.toInt())}',
                subtitle: 'Gross Order Value',
                icon: Icons.currency_rupee,
                accentColor: const Color(0xFF059669),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Container(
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
                          Icon(Icons.flash_on_rounded, color: AppColors.ucPurple),
                          SizedBox(width: 8),
                          Text(
                            'Quick Operations',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _actionChip(
                            icon: Icons.verified_user,
                            label: 'Review Partner KYC',
                            onTap: () => onNavigate(2),
                          ),
                          _actionChip(
                            icon: Icons.manage_accounts,
                            label: 'Manage Roles',
                            onTap: () => onNavigate(1),
                          ),
                          _actionChip(
                            icon: Icons.assignment,
                            label: 'Monitor Live Bookings',
                            onTap: () => onNavigate(3),
                          ),
                          _actionChip(
                            icon: Icons.miscellaneous_services,
                            label: 'Service Catalog',
                            onTap: () => onNavigate(4),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: Container(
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
                          Icon(Icons.code, color: AppColors.ucPurple),
                          SizedBox(width: 8),
                          Text(
                            'Node.js Functions',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _functionRow('bootstrapAdmin', 'Ready (Node 20)'),
                      _functionRow('setUserRole', 'Custom Claims'),
                      _functionRow('verifyPartner', 'KYC & Auth Sync'),
                      _functionRow('listAllUsers', 'Firebase Admin SDK'),
                      _functionRow('getAdminStats', 'Real-time Aggregator'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    String? badge,
  }) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.ucBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ucMediumGrey,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: accentColor, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: AppColors.ucBlack,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: AppColors.ucMediumGrey),
              ),
              if (badge != null) ...[
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.amber.shade200),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.amber.shade900,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ActionChip(
      avatar: Icon(icon, size: 16, color: AppColors.ucPurple),
      label: Text(label),
      backgroundColor: AppColors.ucPurpleLight,
      labelStyle: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.ucPurple,
      ),
      side: const BorderSide(color: Color(0xFFD6E8B5)),
      onPressed: onTap,
    );
  }

  Widget _functionRow(String name, String role) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            name,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              fontFamily: 'monospace',
              color: AppColors.ucBlack,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.ucLightGrey,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              role,
              style: const TextStyle(fontSize: 11, color: AppColors.ucMediumGrey),
            ),
          ),
        ],
      ),
    );
  }
}
