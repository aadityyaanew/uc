import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/admin_models.dart';
import '../../services/admin_service.dart';
import 'widgets/admin_sidebar.dart';
import 'widgets/admin_topbar.dart';
import 'views/admin_overview_view.dart';
import 'views/admin_users_view.dart';
import 'views/admin_partners_view.dart';
import 'views/admin_bookings_view.dart';
import 'views/admin_catalog_view.dart';
import 'views/admin_security_view.dart';

class AdminScreen extends StatefulWidget {
  final VoidCallback onBackToApp;

  const AdminScreen({
    super.key,
    required this.onBackToApp,
  });

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final AdminService _adminService = AdminService();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _selectedNavIndex = 0;
  bool _isLoading = true;
  bool _isAdmin = false;
  AdminStats _stats = const AdminStats();
  List<AdminUser> _users = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final isAdmin = await _adminService.checkIsAdmin();
      final stats = await _adminService.getAdminStats();
      final users = await _adminService.listAllUsers();

      if (mounted) {
        setState(() {
          _isAdmin = isAdmin;
          _stats = stats;
          _users = users;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Notice: $e')),
        );
      }
    }
  }

  Future<void> _handleBootstrapAdmin() async {
    final textController = TextEditingController(text: 'uc_admin_secure_2026');
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.security, color: AppColors.ucPurple),
            SizedBox(width: 8),
            Text('Activate Admin Role', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter the backend bootstrap secret key to grant your account full Admin custom claims and privileges.',
              style: TextStyle(fontSize: 13, color: AppColors.ucMediumGrey),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: textController,
              decoration: InputDecoration(
                labelText: 'Bootstrap Secret Key',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                filled: true,
                fillColor: AppColors.ucLightGrey,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.ucPurple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Grant Admin Access'),
          ),
        ],
      ),
    );

    if (result == true) {
      setState(() => _isLoading = true);
      try {
        final res = await _adminService.bootstrapAdmin(textController.text.trim());
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: AppColors.ucGreen,
              content: Text(res['message'] ?? 'Admin role activated successfully!'),
            ),
          );
          _loadData();
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(backgroundColor: Colors.red, content: Text('Error: $e')),
          );
        }
      }
    }
  }

  Future<void> _changeUserRole(AdminUser user, String newRole) async {
    try {
      await _adminService.setUserRole(user.uid, newRole);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Updated ${user.displayName} role to $newRole.')),
        );
        _loadData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: Colors.red, content: Text('Failed: $e')),
        );
      }
    }
  }

  Future<void> _updatePartnerVerification(AdminUser user, String status) async {
    try {
      await _adminService.verifyPartner(user.uid, status);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: status == 'verified' ? AppColors.ucGreen : Colors.orange,
            content: Text('Partner ${user.displayName} status: $status'),
          ),
        );
        _loadData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: Colors.red, content: Text('Failed: $e')),
        );
      }
    }
  }

  Future<void> _toggleUserDisabled(AdminUser user) async {
    final willDisable = !user.disabled;
    try {
      await _adminService.toggleUserDisabled(user.uid, willDisable);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${user.displayName} is now ${willDisable ? "Disabled" : "Active"}.',
            ),
          ),
        );
        _loadData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: Colors.red, content: Text('Failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF8F9FB),
      drawer: isDesktop
          ? null
          : Drawer(
              child: AdminSidebar(
                selectedIndex: _selectedNavIndex,
                onSelectIndex: (idx) => setState(() => _selectedNavIndex = idx),
                isAdmin: _isAdmin,
                totalUsers: _users.length,
                pendingPartners: _stats.pendingPartners,
                totalBookings: _stats.totalBookings,
                onExit: widget.onBackToApp,
                isMobile: true,
              ),
            ),
      body: Row(
        children: [
          if (isDesktop)
            AdminSidebar(
              selectedIndex: _selectedNavIndex,
              onSelectIndex: (idx) => setState(() => _selectedNavIndex = idx),
              isAdmin: _isAdmin,
              totalUsers: _users.length,
              pendingPartners: _stats.pendingPartners,
              totalBookings: _stats.totalBookings,
              onExit: widget.onBackToApp,
              isMobile: false,
            ),
          Expanded(
            child: Column(
              children: [
                AdminTopbar(
                  selectedIndex: _selectedNavIndex,
                  isAdmin: _isAdmin,
                  isDesktop: isDesktop,
                  onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
                  onClaimAdmin: _handleBootstrapAdmin,
                  onRefresh: _loadData,
                ),
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(color: AppColors.ucPurple),
                        )
                      : _buildActiveView(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveView() {
    switch (_selectedNavIndex) {
      case 0:
        return AdminOverviewView(
          stats: _stats,
          onNavigate: (idx) => setState(() => _selectedNavIndex = idx),
        );
      case 1:
        return AdminUsersView(
          users: _users,
          onChangeRole: _changeUserRole,
          onToggleDisabled: _toggleUserDisabled,
        );
      case 2:
        return AdminPartnersView(
          users: _users,
          onUpdateVerification: _updatePartnerVerification,
          onGoToUsers: () => setState(() => _selectedNavIndex = 1),
        );
      case 3:
        return AdminBookingsView(adminService: _adminService);
      case 4:
        return const AdminCatalogView();
      case 5:
        return AdminSecurityView(onClaimAdmin: _handleBootstrapAdmin);
      default:
        return AdminOverviewView(
          stats: _stats,
          onNavigate: (idx) => setState(() => _selectedNavIndex = idx),
        );
    }
  }
}
