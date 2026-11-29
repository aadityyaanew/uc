import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';

class AdminSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelectIndex;
  final bool isAdmin;
  final int totalUsers;
  final int pendingPartners;
  final int totalBookings;
  final VoidCallback onExit;
  final bool isMobile;

  const AdminSidebar({
    super.key,
    required this.selectedIndex,
    required this.onSelectIndex,
    required this.isAdmin,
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
        color: Color(0xFF14171F),
        border: Border(
          right: BorderSide(color: Color(0xFF232733), width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Brand Logo Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFF232733), width: 1),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.ucPurple,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings_rounded,
                    color: Colors.white,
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
                        color: Colors.white,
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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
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
                _sectionTitle('BACKEND & SYSTEM'),
                _navItem(
                  context: context,
                  index: 5,
                  icon: Icons.security_outlined,
                  title: 'Security & Functions',
                ),
              ],
            ),
          ),

          // Bottom Admin Profile & Exit
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFF232733), width: 1),
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E2330),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isAdmin ? AppColors.ucGreen : Colors.amber.shade700,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isAdmin ? Icons.verified : Icons.lock_clock,
                        size: 16,
                        color: isAdmin ? AppColors.ucGreen : Colors.amber.shade400,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isAdmin ? 'Admin Mode (Active)' : 'Standard Access',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isAdmin ? AppColors.ucGreen : Colors.amber.shade200,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: onExit,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.arrow_back, color: Colors.white70, size: 16),
                        SizedBox(width: 8),
                        Text(
                          'Exit to WebApp',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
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
          color: Color(0xFF6B7280),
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
        color: isSelected ? AppColors.ucPurple : Colors.transparent,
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
                  color: isSelected ? Colors.white : const Color(0xFF9CA3AF),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? Colors.white : const Color(0xFFD1D5DB),
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: badgeColor ?? (isSelected ? Colors.white24 : const Color(0xFF262C3A)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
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
