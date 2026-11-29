import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../data/uc_data.dart';
import '../../models/admin_models.dart';
import '../../services/admin_service.dart';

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

  int _selectedNavIndex = 0; // 0: Overview, 1: Users, 2: Partners KYC, 3: Bookings, 4: Services, 5: Security & Functions
  bool _isLoading = true;
  bool _isAdmin = false;
  AdminStats _stats = const AdminStats();
  List<AdminUser> _users = [];
  String _userSearchQuery = '';
  String _userRoleFilter = 'all';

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

  // --- ACTIONS --- //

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
      // Left Slide Drawer for Mobile/Tablet
      drawer: isDesktop ? null : Drawer(child: _buildSidebar(isMobile: true)),
      body: Row(
        children: [
          // Persistent Left Sidebar for Desktop
          if (isDesktop) _buildSidebar(isMobile: false),

          // Main View Content Area
          Expanded(
            child: Column(
              children: [
                _buildTopBar(isDesktop),
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(color: AppColors.ucPurple),
                        )
                      : _buildActiveView(isDesktop),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= 1. LEFT SIDEBAR ================= //

  Widget _buildSidebar({required bool isMobile}) {
    final pendingCount = _stats.pendingPartners;

    return Container(
      width: 270,
      decoration: const BoxDecoration(
        color: Color(0xFF14171F), // Modern sleek dark admin sidebar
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
                _sidebarSectionTitle('MANAGEMENT'),
                _sidebarNavItem(
                  index: 0,
                  icon: Icons.grid_view_rounded,
                  title: 'Overview & KPIs',
                  isMobile: isMobile,
                ),
                _sidebarNavItem(
                  index: 1,
                  icon: Icons.people_alt_outlined,
                  title: 'Users & Customers',
                  badge: '${_users.length}',
                  isMobile: isMobile,
                ),
                _sidebarNavItem(
                  index: 2,
                  icon: Icons.verified_user_outlined,
                  title: 'Partners & KYC',
                  badge: pendingCount > 0 ? '$pendingCount pending' : null,
                  badgeColor: Colors.amber.shade700,
                  isMobile: isMobile,
                ),
                _sidebarNavItem(
                  index: 3,
                  icon: Icons.assignment_outlined,
                  title: 'Live Bookings',
                  badge: '${_stats.totalBookings}',
                  isMobile: isMobile,
                ),
                _sidebarNavItem(
                  index: 4,
                  icon: Icons.miscellaneous_services_outlined,
                  title: 'Service Catalog',
                  isMobile: isMobile,
                ),

                const SizedBox(height: 20),
                _sidebarSectionTitle('BACKEND & SYSTEM'),
                _sidebarNavItem(
                  index: 5,
                  icon: Icons.security_outlined,
                  title: 'Security & Functions',
                  isMobile: isMobile,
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
                // Admin Status Pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E2330),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _isAdmin ? AppColors.ucGreen : Colors.amber.shade700,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isAdmin ? Icons.verified : Icons.lock_clock,
                        size: 16,
                        color: _isAdmin ? AppColors.ucGreen : Colors.amber.shade400,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _isAdmin ? 'Admin Mode (Active)' : 'Standard Access',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _isAdmin ? AppColors.ucGreen : Colors.amber.shade200,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Exit Button
                InkWell(
                  onTap: widget.onBackToApp,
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

  Widget _sidebarSectionTitle(String text) {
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

  Widget _sidebarNavItem({
    required int index,
    required IconData icon,
    required String title,
    String? badge,
    Color? badgeColor,
    required bool isMobile,
  }) {
    final isSelected = _selectedNavIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: isSelected ? AppColors.ucPurple : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            setState(() => _selectedNavIndex = index);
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

  // ================= 2. TOP HEADER ================= //

  Widget _buildTopBar(bool isDesktop) {
    final titles = [
      'Overview & Platform Metrics',
      'Users & Customers Management',
      'Service Partners & KYC Verification',
      'Live Bookings Dispatcher',
      'Service Catalog & Pricing',
      'Security & Node.js Cloud Functions',
    ];

    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.ucBorder)),
      ),
      child: Row(
        children: [
          // Drawer hamburger for mobile/tablet
          if (!isDesktop) ...[
            IconButton(
              icon: const Icon(Icons.menu, color: AppColors.ucDarkGrey),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            const SizedBox(width: 8),
          ],

          // View Title & Breadcrumb
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titles[_selectedNavIndex],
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

          // Claim Admin Access button (if not active)
          if (!_isAdmin)
            ElevatedButton.icon(
              onPressed: _handleBootstrapAdmin,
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

          // Refresh Button
          IconButton(
            tooltip: 'Refresh All Data',
            icon: const Icon(Icons.refresh_rounded, color: AppColors.ucDarkGrey),
            onPressed: _loadData,
          ),
        ],
      ),
    );
  }

  // ================= 3. ACTIVE VIEW SWITCHER ================= //

  Widget _buildActiveView(bool isDesktop) {
    switch (_selectedNavIndex) {
      case 0:
        return _buildOverviewView(isDesktop);
      case 1:
        return _buildUsersView(isDesktop);
      case 2:
        return _buildPartnersView(isDesktop);
      case 3:
        return _buildBookingsView(isDesktop);
      case 4:
        return _buildCatalogView(isDesktop);
      case 5:
        return _buildSecurityView(isDesktop);
      default:
        return _buildOverviewView(isDesktop);
    }
  }

  // ================= VIEW 0: OVERVIEW ================= //

  Widget _buildOverviewView(bool isDesktop) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // KPI Metric Cards
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _metricCard(
                title: 'Total Registered Users',
                value: '${_stats.totalUsers}',
                subtitle: '${_stats.totalCustomers} Customers',
                icon: Icons.people_alt_outlined,
                accentColor: const Color(0xFF2563EB),
              ),
              _metricCard(
                title: 'Verified Partners',
                value: '${_stats.verifiedPartners}',
                subtitle: '${_stats.pendingPartners} Pending Approval',
                icon: Icons.handshake_outlined,
                accentColor: AppColors.ucGreen,
                badge: _stats.pendingPartners > 0 ? '${_stats.pendingPartners} KYC Pending' : null,
              ),
              _metricCard(
                title: 'Total Bookings',
                value: '${_stats.totalBookings}',
                subtitle: '${_stats.activeBookings} in progress',
                icon: Icons.assignment_outlined,
                accentColor: const Color(0xFF7C3AED),
              ),
              _metricCard(
                title: 'Platform Volume',
                value: '₹${NumberFormat('#,##,###').format(_stats.totalRevenue.toInt())}',
                subtitle: 'Gross Order Value',
                icon: Icons.currency_rupee,
                accentColor: const Color(0xFF059669),
              ),
            ],
          ),

          const SizedBox(height: 28),

          // Two-column section: Quick Actions + Backend Cloud Functions
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Quick Operations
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
                            onTap: () => setState(() => _selectedNavIndex = 2),
                          ),
                          _actionChip(
                            icon: Icons.manage_accounts,
                            label: 'Manage Roles',
                            onTap: () => setState(() => _selectedNavIndex = 1),
                          ),
                          _actionChip(
                            icon: Icons.assignment,
                            label: 'Monitor Live Bookings',
                            onTap: () => setState(() => _selectedNavIndex = 3),
                          ),
                          _actionChip(
                            icon: Icons.security,
                            label: 'Security & Secret Key',
                            onTap: () => setState(() => _selectedNavIndex = 5),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 16),

              // Right: Cloud Functions Summary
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
                      _functionStatusRow('bootstrapAdmin', 'Ready (Node 20)'),
                      _functionStatusRow('setUserRole', 'Custom Claims'),
                      _functionStatusRow('verifyPartner', 'KYC & Auth Sync'),
                      _functionStatusRow('listAllUsers', 'Firebase Admin SDK'),
                      _functionStatusRow('getAdminStats', 'Real-time Aggregator'),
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

  Widget _functionStatusRow(String name, String role) {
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

  // ================= VIEW 1: USERS ================= //

  Widget _buildUsersView(bool isDesktop) {
    final filteredUsers = _users.where((u) {
      final matchesSearch = u.displayName.toLowerCase().contains(_userSearchQuery.toLowerCase()) ||
          u.email.toLowerCase().contains(_userSearchQuery.toLowerCase()) ||
          u.uid.contains(_userSearchQuery);
      if (!matchesSearch) return false;
      if (_userRoleFilter == 'all') return true;
      return u.role.toLowerCase() == _userRoleFilter.toLowerCase();
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Filter Bar
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (val) => setState(() => _userSearchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Search by user name, email, or Firebase UID...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.ucBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.ucBorder),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Wrap(
                spacing: 8,
                children: [
                  _roleFilterChip('all', 'All (${_users.length})'),
                  _roleFilterChip('customer', 'Customers'),
                  _roleFilterChip('partner', 'Partners'),
                  _roleFilterChip('admin', 'Admins'),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          Expanded(
            child: filteredUsers.isEmpty
                ? const Center(
                    child: Text(
                      'No matching users found.',
                      style: TextStyle(color: AppColors.ucMediumGrey),
                    ),
                  )
                : ListView.separated(
                    itemCount: filteredUsers.length,
                    separatorBuilder: (_, index) => const SizedBox(height: 12),
                    itemBuilder: (ctx, index) => _userRowCard(filteredUsers[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _roleFilterChip(String role, String label) {
    final isSelected = _userRoleFilter == role;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _userRoleFilter = role),
      selectedColor: AppColors.ucPurple,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.ucDarkGrey,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
    );
  }

  Widget _userRowCard(AdminUser user) {
    final isAdmin = user.role == 'admin';
    final isPartner = user.role == 'partner';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: user.disabled ? Colors.red.shade200 : AppColors.ucBorder,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: isAdmin
                ? AppColors.ucPurpleLight
                : isPartner
                    ? AppColors.ucGreenLight
                    : AppColors.ucLightGrey,
            radius: 20,
            child: Icon(
              isAdmin
                  ? Icons.admin_panel_settings
                  : isPartner
                      ? Icons.handshake
                      : Icons.person,
              color: isAdmin
                  ? AppColors.ucPurple
                  : isPartner
                      ? AppColors.ucGreen
                      : AppColors.ucDarkGrey,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      user.displayName.isEmpty ? 'User' : user.displayName,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: user.disabled ? AppColors.ucMediumGrey : AppColors.ucBlack,
                        decoration: user.disabled ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isAdmin
                            ? AppColors.ucPurpleLight
                            : isPartner
                                ? AppColors.ucGreenLight
                                : AppColors.ucLightGrey,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        user.role.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: isAdmin
                              ? AppColors.ucPurple
                              : isPartner
                                  ? AppColors.ucGreen
                                  : AppColors.ucDarkGrey,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${user.email} • UID: ${user.uid}',
                  style: const TextStyle(fontSize: 12, color: AppColors.ucMediumGrey),
                ),
              ],
            ),
          ),

          // Role changer
          PopupMenuButton<String>(
            tooltip: 'Change Role',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.ucBorder),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Text('Change Role', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  Icon(Icons.arrow_drop_down, size: 18),
                ],
              ),
            ),
            onSelected: (role) => _changeUserRole(user, role),
            itemBuilder: (ctx) => [
              const PopupMenuItem(value: 'customer', child: Text('Customer')),
              const PopupMenuItem(value: 'partner', child: Text('Service Partner')),
              const PopupMenuItem(value: 'admin', child: Text('Admin')),
            ],
          ),

          const SizedBox(width: 8),

          IconButton(
            tooltip: user.disabled ? 'Enable Account' : 'Disable Account',
            icon: Icon(
              user.disabled ? Icons.block : Icons.check_circle_outline,
              color: user.disabled ? Colors.red : AppColors.ucGreen,
              size: 20,
            ),
            onPressed: () => _toggleUserDisabled(user),
          ),
        ],
      ),
    );
  }

  // ================= VIEW 2: PARTNER KYC ================= //

  Widget _buildPartnersView(bool isDesktop) {
    final partners = _users.where((u) => u.role == 'partner').toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Partner Verification Pipeline',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const Spacer(),
              Text(
                '${partners.length} Total Partners registered',
                style: const TextStyle(fontSize: 13, color: AppColors.ucMediumGrey),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Expanded(
            child: partners.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.handshake_outlined, size: 48, color: AppColors.ucMediumGrey),
                        const SizedBox(height: 12),
                        const Text(
                          'No partners registered yet.',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Promote any registered customer to "Service Partner" in the Users tab.',
                          style: TextStyle(color: AppColors.ucMediumGrey, fontSize: 13),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.ucPurple),
                          onPressed: () => setState(() => _selectedNavIndex = 1),
                          child: const Text('Go to Users Management'),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: partners.length,
                    separatorBuilder: (_, index) => const SizedBox(height: 12),
                    itemBuilder: (ctx, index) {
                      final p = partners[index];
                      return Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: p.isVerified ? AppColors.ucBorder : Colors.amber.shade300,
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: p.isVerified ? AppColors.ucGreenLight : Colors.amber.shade50,
                              radius: 24,
                              child: Icon(
                                p.isVerified ? Icons.check_circle : Icons.pending_actions,
                                color: p.isVerified ? AppColors.ucGreen : Colors.amber.shade900,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        p.displayName,
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                                      ),
                                      const SizedBox(width: 10),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: p.isVerified ? AppColors.ucGreenLight : Colors.amber.shade50,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          p.isVerified ? 'VERIFIED PARTNER' : 'PENDING KYC APPROVAL',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: p.isVerified ? AppColors.ucGreen : Colors.amber.shade900,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${p.email} • UID: ${p.uid}',
                                    style: const TextStyle(fontSize: 12, color: AppColors.ucMediumGrey),
                                  ),
                                ],
                              ),
                            ),

                            // Verification Buttons
                            if (!p.isVerified) ...[
                              ElevatedButton.icon(
                                onPressed: () => _updatePartnerVerification(p, 'verified'),
                                icon: const Icon(Icons.check, size: 16),
                                label: const Text('Approve KYC'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.ucGreen,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton.icon(
                                onPressed: () => _updatePartnerVerification(p, 'rejected'),
                                icon: const Icon(Icons.close, size: 16),
                                label: const Text('Reject'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  side: const BorderSide(color: Colors.red),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ] else ...[
                              OutlinedButton.icon(
                                onPressed: () => _updatePartnerVerification(p, 'pending'),
                                icon: const Icon(Icons.undo, size: 16),
                                label: const Text('Revoke Verification'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.ucMediumGrey,
                                  side: const BorderSide(color: AppColors.ucBorder),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // ================= VIEW 3: LIVE BOOKINGS ================= //

  Widget _buildBookingsView(bool isDesktop) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _adminService.streamAllBookings(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.ucPurple));
        }

        final bookings = snapshot.data ?? [];
        if (bookings.isEmpty) {
          return const Center(
            child: Text(
              'No customer bookings recorded in Firestore yet.',
              style: TextStyle(color: AppColors.ucMediumGrey),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(24),
          itemCount: bookings.length,
          separatorBuilder: (_, index) => const SizedBox(height: 12),
          itemBuilder: (ctx, index) {
            final b = bookings[index];
            final id = b['id'] ?? 'N/A';
            final status = b['status'] ?? 'Confirmed';
            final serviceName = b['serviceName'] ?? 'Service';
            final date = b['date'] ?? '';
            final timeSlot = b['timeSlot'] ?? '';
            final amount = b['totalAmount'] ?? b['price'] ?? 0;
            final partner = b['professionalName'] ?? 'Unassigned';

            return Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.ucBorder),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.ucPurpleLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.assignment, color: AppColors.ucPurple),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          serviceName,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ID: $id • $date at $timeSlot • ₹$amount',
                          style: const TextStyle(fontSize: 12, color: AppColors.ucMediumGrey),
                        ),
                        Text(
                          'Partner: $partner',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),

                  // Status Dropdown
                  DropdownButton<String>(
                    value: ['Confirmed', 'In Progress', 'Completed', 'Cancelled'].contains(status)
                        ? status
                        : 'Confirmed',
                    underline: const SizedBox(),
                    items: ['Confirmed', 'In Progress', 'Completed', 'Cancelled']
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (newStatus) {
                      if (newStatus != null) {
                        _adminService.updateBookingStatus(id, newStatus);
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ================= VIEW 4: CATALOG ================= //

  Widget _buildCatalogView(bool isDesktop) {
    final categories = UCData.categories;

    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: categories.length,
      separatorBuilder: (_, index) => const SizedBox(height: 16),
      itemBuilder: (ctx, index) {
        final cat = categories[index];
        final services =
            UCData.allServices.where((s) => s.categoryId == cat.id).toList();

        return Container(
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
                children: [
                  Text(
                    cat.title,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  Text(
                    '${services.length} Services',
                    style: const TextStyle(fontSize: 12, color: AppColors.ucMediumGrey),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: services.map((s) {
                  return Container(
                    width: 220,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.ucCardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.ucBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.name,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '₹${s.price.toInt()} • ${s.duration}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ucPurple,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  // ================= VIEW 5: SECURITY & FUNCTIONS ================= //

  Widget _buildSecurityView(bool isDesktop) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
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
                    Icon(Icons.security, color: AppColors.ucPurple),
                    SizedBox(width: 8),
                    Text(
                      'Admin Bootstrap & Secret Key',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'The Node.js backend (`functions/index.js`) protects role elevation with `BOOTSTRAP_SECRET`:\n'
                  'Key: `uc_admin_secure_2026`\n'
                  'Calling `bootstrapAdmin` writes custom claim `{ role: "admin" }` to Firebase Auth token.',
                  style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.ucDarkGrey),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _handleBootstrapAdmin,
                  icon: const Icon(Icons.key, size: 16),
                  label: const Text('Re-Claim / Verify Admin Token'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.ucPurple,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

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
                    Icon(Icons.cloud_done, color: AppColors.ucGreen),
                    SizedBox(width: 8),
                    Text(
                      'Firebase Project & Configuration',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Text(
                  '• Project ID: ucapp-68568\n'
                  '• Web App ID: 1:641389628878:web:cc57e39362e5616ecd2f9f\n'
                  '• Node Runtime: Node.js 20 (Cloud Functions v2)\n'
                  '• Firestore Security: Authenticated Admin rule checks `request.auth.token.role == "admin"`',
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
