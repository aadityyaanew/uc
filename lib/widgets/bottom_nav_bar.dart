import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../state/app_state.dart';

class BottomNavBar extends StatelessWidget {
  final AppState state;

  const BottomNavBar({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final activeIndex = state.activeTabIndex;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: AppColors.ucBorder, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(
                icon: Icons.home_filled,
                label: 'UC Home',
                index: 0,
                isActive: activeIndex == 0,
              ),
              _navItem(
                icon: Icons.calendar_month_outlined,
                label: 'Bookings',
                index: 1,
                isActive: activeIndex == 1,
                badgeCount: state.bookings.where((b) => b.status == 'Confirmed').length,
              ),
              _navItem(
                icon: Icons.shield_outlined,
                label: 'Native',
                index: 2,
                isActive: activeIndex == 2,
              ),
              _navItem(
                icon: Icons.person_outline,
                label: 'Account',
                index: 3,
                isActive: activeIndex == 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required String label,
    required int index,
    required bool isActive,
    int? badgeCount,
  }) {
    return InkWell(
      onTap: () => state.setActiveTab(index),
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 70,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: isActive ? AppColors.ucPurple : AppColors.ucMediumGrey,
                ),
                if (badgeCount != null && badgeCount > 0)
                  Positioned(
                    top: -4,
                    right: -8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.ucPurple,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$badgeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? AppColors.ucPurple : AppColors.ucMediumGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
