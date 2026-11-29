import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../state/app_state.dart';
import '../widgets/modals.dart';
import '../widgets/auth_modal.dart';
import 'admin/admin_screen.dart';

class AccountScreen extends StatelessWidget {
  final AppState state;

  const AccountScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.ucBorder),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.ucPurpleLight,
                      child: Text(
                        state.userName.isNotEmpty ? state.userName[0].toUpperCase() : 'U',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ucPurple,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.userName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ucBlack,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            state.isAuthenticated ? state.userEmail : 'Sign in to sync your bookings across devices',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.ucMediumGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!state.isAuthenticated)
                      ElevatedButton(
                        onPressed: () => AuthModal.show(context, state),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.ucPurple,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                        child: const Text('Sign In', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                      )
                    else
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        onPressed: () {},
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // UC Plus Membership Banner
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2D400E), Color(0xFF6A8E21)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.workspace_premium, color: AppColors.ucStarYellow, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Text(
                                'UC Plus Member',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.check_circle, color: AppColors.ucGreen, size: 16),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '15% extra discount applied on all salon, cleaning & repair orders',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Menu Sections
              _menuGroup(
                title: 'Account Settings',
                items: [
                  _menuItem(
                    icon: Icons.location_on_outlined,
                    title: 'Saved Addresses',
                    subtitle: state.selectedLocation,
                    onTap: () => Modals.showLocationPicker(context, state),
                  ),
                  _menuItem(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'UC Cash & Wallet',
                    subtitle: '₹500 available balance',
                    onTap: () {},
                  ),
                  _menuItem(
                    icon: Icons.payment_outlined,
                    title: 'Payment Methods',
                    subtitle: 'Cards, UPI & Net Banking',
                    onTap: () {},
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Administration Section
              _menuGroup(
                title: 'Administration & Backend',
                items: [
                  _menuItem(
                    icon: Icons.admin_panel_settings_outlined,
                    title: 'Admin Console WebApp',
                    subtitle: 'Manage Users, Partners, KYC Verification & Live Metrics',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (ctx) => AdminScreen(
                            onBackToApp: () => Navigator.pop(ctx),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),

              _menuGroup(
                title: 'Support & Safety',
                items: [
                  _menuItem(
                    icon: Icons.health_and_safety_outlined,
                    title: 'UC Safety & Hygiene Standards',
                    subtitle: 'Vaccinated professionals, PPE kits & sanitized tools',
                    onTap: () {},
                  ),
                  _menuItem(
                    icon: Icons.help_outline,
                    title: 'Help Center & FAQs',
                    subtitle: 'Instant 24x7 chat support',
                    onTap: () {},
                  ),
                  _menuItem(
                    icon: Icons.policy_outlined,
                    title: 'Terms of Service & Privacy Policy',
                    onTap: () {},
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Auth Action Button
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    if (state.isAuthenticated) {
                      state.logout();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Logged out of Firebase session')),
                      );
                    } else {
                      AuthModal.show(context, state);
                    }
                  },
                  icon: Icon(
                    state.isAuthenticated ? Icons.logout : Icons.login,
                    color: state.isAuthenticated ? Colors.red : AppColors.ucPurple,
                    size: 18,
                  ),
                  label: Text(
                    state.isAuthenticated ? 'Log Out' : 'Sign In with Email & Password',
                    style: TextStyle(
                      color: state.isAuthenticated ? Colors.red : AppColors.ucPurple,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'Urban Company WebApp v3.50.1 (Clone UI)',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuGroup({required String title, required List<Widget> items}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.ucMediumGrey,
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.ucBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        leading: Icon(icon, color: AppColors.ucDarkGrey, size: 22),
        title: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ucBlack),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: AppColors.ucMediumGrey),
              )
            : null,
        trailing: const Icon(Icons.chevron_right, size: 18, color: AppColors.ucMediumGrey),
        onTap: onTap,
      ),
    );
  }
}
