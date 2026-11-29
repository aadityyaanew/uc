import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../state/app_state.dart';
import 'modals.dart';
import 'auth_modal.dart';
import '../screens/admin/admin_screen.dart';

class AppHeader extends StatelessWidget {
  final AppState state;

  const AppHeader({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppColors.ucBorder, width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1200),
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 24 : 16,
              vertical: 12,
            ),
            child: isDesktop ? _buildDesktopHeader(context) : _buildMobileHeader(context),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopHeader(BuildContext context) {
    return Row(
      children: [
        // Brand Logo
        InkWell(
          onTap: () {
            state.selectCategory(null);
            state.setActiveTab(0);
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Image.asset(
              'assets/images/logo.png',
              height: 34,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Image.network(
                'https://the-cleaning-bee-1.vercel.app/logo-wordmark.png',
                height: 34,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        const SizedBox(width: 32),

        // Location Picker
        InkWell(
          onTap: () => Modals.showLocationPicker(context, state),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.ucLightGrey,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.location_on, size: 18, color: AppColors.ucPurple),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 200),
                  child: Text(
                    state.selectedLocation,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ucBlack,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.ucMediumGrey),
              ],
            ),
          ),
        ),
        const SizedBox(width: 20),

        // Search Bar
        Expanded(
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.ucLightGrey,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.ucBorder),
            ),
            child: TextField(
              onChanged: (val) => state.setSearchQuery(val),
              decoration: const InputDecoration(
                hintText: 'Search for "AC service", "Salon", "Deep cleaning"...',
                hintStyle: TextStyle(fontSize: 13, color: AppColors.ucMediumGrey),
                prefixIcon: Icon(Icons.search, size: 20, color: AppColors.ucMediumGrey),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 24),

        // Quick Links / Navigation
        _desktopNavButton(
          title: 'Native',
          icon: Icons.shield_outlined,
          isSelected: state.activeTabIndex == 2,
          onTap: () => state.setActiveTab(2),
        ),
        const SizedBox(width: 12),
        _desktopNavButton(
          title: 'Bookings',
          icon: Icons.calendar_today_outlined,
          isSelected: state.activeTabIndex == 1,
          onTap: () => state.setActiveTab(1),
        ),
        const SizedBox(width: 12),
        _desktopNavButton(
          title: 'Admin',
          icon: Icons.admin_panel_settings_outlined,
          isSelected: false,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (ctx) => AdminScreen(onBackToApp: () => Navigator.pop(ctx)),
              ),
            );
          },
        ),
        const SizedBox(width: 16),

        // Cart Icon with Badge
        Stack(
          clipBehavior: Clip.none,
          children: [
            InkWell(
              onTap: () {
                if (!state.isCartEmpty) {
                  Modals.showCheckoutModal(context, state);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Your cart is empty. Add a service to proceed!'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: state.isCartEmpty ? AppColors.ucLightGrey : AppColors.ucPurpleLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: state.isCartEmpty ? AppColors.ucBorder : AppColors.ucPurple,
                  ),
                ),
                child: Icon(
                  Icons.shopping_bag_outlined,
                  size: 20,
                  color: state.isCartEmpty ? AppColors.ucBlack : AppColors.ucPurple,
                ),
              ),
            ),
            if (state.totalCartItemsCount > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.ucPurple,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${state.totalCartItemsCount}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 16),

        // Profile / Account / Sign In
        InkWell(
          onTap: () {
            if (state.isAuthenticated) {
              state.setActiveTab(3);
            } else {
              AuthModal.show(context, state);
            }
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: state.isAuthenticated ? Colors.transparent : AppColors.ucPurple,
              border: Border.all(color: state.isAuthenticated ? AppColors.ucBorder : AppColors.ucPurple),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  state.isAuthenticated ? Icons.person_outline : Icons.login,
                  size: 18,
                  color: state.isAuthenticated ? AppColors.ucBlack : Colors.white,
                ),
                const SizedBox(width: 6),
                Text(
                  state.isAuthenticated ? state.userName : 'Sign In',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: state.isAuthenticated ? AppColors.ucBlack : Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileHeader(BuildContext context) {
    return Column(
      children: [
        // Brand Row with Logo + Cart + Account
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              onTap: () {
                state.selectCategory(null);
                state.setActiveTab(0);
              },
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/logo.png',
                height: 26,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Image.network(
                  'https://the-cleaning-bee-1.vercel.app/logo-wordmark.png',
                  height: 26,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Row(
              children: [
                // Cart icon
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      onPressed: () {
                        if (!state.isCartEmpty) {
                          Modals.showCheckoutModal(context, state);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Your cart is empty!'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.shopping_bag_outlined, color: AppColors.ucBlack),
                    ),
                    if (state.totalCartItemsCount > 0)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.ucPurple,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                          child: Text(
                            '${state.totalCartItemsCount}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                IconButton(
                  icon: Icon(
                    state.isAuthenticated ? Icons.person : Icons.login,
                    color: AppColors.ucBlack,
                    size: 22,
                  ),
                  onPressed: () {
                    if (state.isAuthenticated) {
                      state.setActiveTab(3);
                    } else {
                      AuthModal.show(context, state);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Location bar
        InkWell(
          onTap: () => Modals.showLocationPicker(context, state),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.ucLightGrey,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.ucBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on, size: 18, color: AppColors.ucPurple),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    state.selectedLocation,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ucBlack,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down, size: 16, color: AppColors.ucBlack),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Search Bar
        Container(
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.ucLightGrey,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.ucBorder),
          ),
          child: TextField(
            onChanged: (val) => state.setSearchQuery(val),
            decoration: InputDecoration(
              hintText: 'Search for services (AC, Salon, Cleaning)...',
              hintStyle: const TextStyle(fontSize: 13, color: AppColors.ucMediumGrey),
              prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.ucMediumGrey),
              suffixIcon: state.searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 16, color: AppColors.ucMediumGrey),
                      onPressed: () => state.setSearchQuery(''),
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _desktopNavButton({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.ucPurpleLight : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? AppColors.ucPurple : AppColors.ucDarkGrey,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? AppColors.ucPurple : AppColors.ucDarkGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
