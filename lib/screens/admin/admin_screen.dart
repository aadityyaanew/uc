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
  bool _isSyncing = false;
  late AdminStats _stats;
  late List<AdminUser> _users;

  @override
  void initState() {
    super.initState();
    // Initialize with cached data for instant 0ms render
    _stats = _adminService.cachedStats;
    _users = _adminService.cachedUsers;
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isSyncing = true);
    try {
      final result = await _adminService.fetchDashboardData();
      if (mounted) {
        setState(() {
          _stats = result.stats;
          _users = result.users;
          _isSyncing = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isSyncing = false);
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
                  isDesktop: isDesktop,
                  onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
                  onRefresh: _loadData,
                ),
                if (_isSyncing)
                  const LinearProgressIndicator(
                    minHeight: 2,
                    backgroundColor: Colors.transparent,
                    color: AppColors.ucPurple,
                  ),
                Expanded(
                  child: _buildActiveView(),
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
        return AdminBookingsView(
          adminService: _adminService,
          users: _users,
        );
      case 4:
        return AdminCatalogView(adminService: _adminService);
      case 5:
        return const AdminSecurityView();
      default:
        return AdminOverviewView(
          stats: _stats,
          onNavigate: (idx) => setState(() => _selectedNavIndex = idx),
        );
    }
  }
}
