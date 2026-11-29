import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../models/admin_models.dart';

class AdminUsersView extends StatefulWidget {
  final List<AdminUser> users;
  final Function(AdminUser user, String newRole) onChangeRole;
  final Function(AdminUser user) onToggleDisabled;

  const AdminUsersView({
    super.key,
    required this.users,
    required this.onChangeRole,
    required this.onToggleDisabled,
  });

  @override
  State<AdminUsersView> createState() => _AdminUsersViewState();
}

class _AdminUsersViewState extends State<AdminUsersView> {
  String _searchQuery = '';
  String _roleFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final filteredUsers = widget.users.where((u) {
      final matchesSearch = u.displayName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          u.email.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          u.uid.contains(_searchQuery);
      if (!matchesSearch) return false;
      if (_roleFilter == 'all') return true;
      return u.role.toLowerCase() == _roleFilter.toLowerCase();
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (val) => setState(() => _searchQuery = val),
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
                  _filterChip('all', 'All (${widget.users.length})'),
                  _filterChip('customer', 'Customers'),
                  _filterChip('partner', 'Partners'),
                  _filterChip('admin', 'Admins'),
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
                    itemBuilder: (ctx, index) => _userCard(filteredUsers[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String role, String label) {
    final isSelected = _roleFilter == role;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _roleFilter = role),
      selectedColor: AppColors.ucPurple,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.ucDarkGrey,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
    );
  }

  Widget _userCard(AdminUser user) {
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
            onSelected: (role) => widget.onChangeRole(user, role),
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
            onPressed: () => widget.onToggleDisabled(user),
          ),
        ],
      ),
    );
  }
}
