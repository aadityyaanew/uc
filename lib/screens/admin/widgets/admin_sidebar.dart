import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';

class AdminSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelectIndex;
  final int totalUsers;
  final int pendingPartners;
  final int totalBookings;
  final VoidCallback onExit;
  final bool isMobile;

  const AdminSidebar({
    super.key,
    required this.selectedIndex,
    required this.onSelectIndex,
    required this.totalUsers,
    required this.pendingPartners,
    required this.totalBookings,
    required this.onExit,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 270,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: AppColors.ucBorder, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Brand Logo Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.ucBorder, width: 1),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.ucPurpleLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFDCEBC3)),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings_rounded,
                    color: AppColors.ucPurple,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Urban Company',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ucBlack,
                        letterSpacing: -0.2,
                      ),
                    ),
                    Text(
                      'ADMIN CONSOLE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ucPurple,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Navigation Links
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              children: [
                _sectionTitle('MANAGEMENT'),
                _navItem(
                  context: context,
                  index: 0,
                  icon: Icons.grid_view_rounded,
                  title: 'Overview & KPIs',
                ),
                _navItem(
                  context: context,
                  index: 1,
                  icon: Icons.people_alt_outlined,
                  title: 'Users & Customers',
                  badge: '$totalUsers',
                ),
                _navItem(
                  context: context,
                  index: 2,
                  icon: Icons.verified_user_outlined,
                  title: 'Partners & KYC',
                  badge: pendingPartners > 0 ? '$pendingPartners pending' : null,
                  badgeColor: Colors.amber.shade700,
                ),
                _navItem(
                  context: context,
                  index: 3,
                  icon: Icons.assignment_outlined,
                  title: 'Live Bookings',
                  badge: '$totalBookings',
                ),
                _navItem(
                  context: context,
                  index: 4,
                  icon: Icons.miscellaneous_services_outlined,
                  title: 'Service Catalog',
                ),

                const SizedBox(height: 20),
                _sectionTitle('SYSTEM'),
                _navItem(
                  context: context,
                  index: 5,
                  icon: Icons.settings_outlined,
                  title: 'System Information',
                ),
              ],
            ),
          ),

          // Bottom Exit Button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.ucBorder, width: 1),
              ),
            ),
            child: InkWell(
              onTap: onExit,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.ucBorder),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.arrow_back, color: AppColors.ucDarkGrey, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Exit to WebApp',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ucBlack,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, top: 10, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: Color(0xFF9CA3AF),
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _navItem({
    required BuildContext context,
    required int index,
    required IconData icon,
    required String title,
    String? badge,
    Color? badgeColor,
  }) {
    final isSelected = selectedIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: isSelected ? AppColors.ucPurpleLight : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            onSelectIndex(index);
            if (isMobile) {
              Navigator.pop(context);
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isSelected ? AppColors.ucPurple : const Color(0xFF6B7280),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? AppColors.ucPurple : const Color(0xFF374151),
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: badgeColor ?? (isSelected ? AppColors.ucPurple : const Color(0xFFF3F4F6)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: badgeColor != null || isSelected ? Colors.white : AppColors.ucDarkGrey,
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
