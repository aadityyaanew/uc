import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../services/admin_service.dart';
import '../../../models/admin_models.dart';

class AdminBookingsView extends StatefulWidget {
  final AdminService adminService;
  final List<AdminUser> users;

  const AdminBookingsView({
    super.key,
    required this.adminService,
    this.users = const [],
  });

  @override
  State<AdminBookingsView> createState() => _AdminBookingsViewState();
}

class _AdminBookingsViewState extends State<AdminBookingsView> {
  String _filterStatus = 'all';

  void _showAssignPartnerDialog(String bookingId, String currentPartner) {
    final partners = widget.users.where((u) => u.role == 'partner').toList();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Assign Service Partner', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Current Assigned: $currentPartner', style: const TextStyle(fontSize: 13, color: AppColors.ucMediumGrey)),
              const SizedBox(height: 16),
              if (partners.isEmpty)
                const Text('No partners registered yet. You can promote registered users to partners under the Users tab.',
                    style: TextStyle(fontSize: 13, color: Colors.red))
              else
                ...partners.map((p) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: p.isVerified ? AppColors.ucGreenLight : AppColors.ucPurpleLight,
                      child: Icon(
                        p.isVerified ? Icons.check_circle : Icons.person_outline,
                        color: p.isVerified ? AppColors.ucGreen : AppColors.ucPurple,
                        size: 20,
                      ),
                    ),
                    title: Text(p.displayName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text('${(p.phone?.isNotEmpty ?? false) ? p.phone! : p.email} • ${p.partnerStatus}', style: const TextStyle(fontSize: 12)),
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.ucPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      onPressed: () async {
                        await widget.adminService.assignPartnerToBooking(
                          bookingId: bookingId,
                          partnerName: p.displayName,
                          partnerUid: p.uid,
                        );
                        if (mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Assigned ${p.displayName} to booking $bookingId!'),
                              backgroundColor: AppColors.ucGreen,
                            ),
                          );
                        }
                      },
                      child: const Text('Assign', style: TextStyle(fontSize: 12)),
                    ),
                  );
                }),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showChangeStatusDialog(String bookingId, String currentStatus) {
    const statuses = ['Pending', 'Confirmed', 'In Progress', 'Completed', 'Cancelled'];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Update Booking Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: statuses.map((status) {
            return ListTile(
              leading: Icon(
                status == currentStatus ? Icons.radio_button_checked : Icons.radio_button_off,
                color: status == currentStatus ? AppColors.ucPurple : AppColors.ucMediumGrey,
              ),
              title: Text(status, style: const TextStyle(fontWeight: FontWeight.w600)),
              onTap: () async {
                await widget.adminService.updateBookingStatus(bookingId, status);
                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Booking status changed to $status'),
                      backgroundColor: AppColors.ucGreen,
                    ),
                  );
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: widget.adminService.streamAllBookings(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.ucPurple));
        }

        final bookings = snapshot.data ?? [];
        final filteredBookings = _filterStatus == 'all'
            ? bookings
            : bookings.where((b) => (b['status'] ?? '').toString().toLowerCase() == _filterStatus.toLowerCase()).toList();

        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Live Booking Management',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.ucBlack),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Assign partner professionals, track service lifecycle, and handle status overrides',
                        style: TextStyle(fontSize: 12, color: AppColors.ucMediumGrey),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    '${bookings.length} Total Platform Bookings',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.ucPurple),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Status Filter Pills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('All Bookings'),
                      selected: _filterStatus == 'all',
                      onSelected: (_) => setState(() => _filterStatus = 'all'),
                      selectedColor: AppColors.ucPurpleLight,
                      checkmarkColor: AppColors.ucPurple,
                    ),
                    const SizedBox(width: 8),
                    ...['Confirmed', 'In Progress', 'Completed', 'Cancelled'].map((status) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(status),
                          selected: _filterStatus.toLowerCase() == status.toLowerCase(),
                          onSelected: (_) => setState(() => _filterStatus = status),
                          selectedColor: AppColors.ucPurpleLight,
                          checkmarkColor: AppColors.ucPurple,
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Booking List
              Expanded(
                child: filteredBookings.isEmpty
                    ? const Center(
                        child: Text(
                          'No bookings match the selected filter.',
                          style: TextStyle(color: AppColors.ucMediumGrey),
                        ),
                      )
                    : ListView.separated(
                        itemCount: filteredBookings.length,
                        separatorBuilder: (_, index) => const SizedBox(height: 12),
                        itemBuilder: (ctx, index) {
                          final b = filteredBookings[index];
                          final id = b['id'] ?? 'N/A';
                          final status = b['status'] ?? 'Confirmed';
                          final serviceName = b['serviceName'] ?? 'Service';
                          final date = b['date'] ?? '';
                          final timeSlot = b['timeSlot'] ?? '';
                          final amount = b['totalAmount'] ?? b['price'] ?? 0;
                          final partner = b['professionalName'] ?? 'Unassigned';

                          Color badgeBg = Colors.blue.shade50;
                          Color badgeText = Colors.blue.shade700;
                          if (status == 'Completed') {
                            badgeBg = Colors.green.shade50;
                            badgeText = Colors.green.shade700;
                          } else if (status == 'Cancelled') {
                            badgeBg = Colors.red.shade50;
                            badgeText = Colors.red.shade700;
                          } else if (status == 'In Progress') {
                            badgeBg = Colors.amber.shade50;
                            badgeText = Colors.amber.shade900;
                          }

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
                                  child: const Icon(Icons.assignment_outlined, color: AppColors.ucPurple, size: 22),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            id,
                                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.ucBlack),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: badgeBg,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              status,
                                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: badgeText),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        serviceName,
                                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Scheduled: $date ($timeSlot)  •  Partner: $partner',
                                        style: const TextStyle(fontSize: 12, color: AppColors.ucMediumGrey),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '₹$amount',
                                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.ucBlack),
                                ),
                                const SizedBox(width: 16),
                                PopupMenuButton<String>(
                                  onSelected: (action) {
                                    if (action == 'assign') {
                                      _showAssignPartnerDialog(id, partner);
                                    } else if (action == 'status') {
                                      _showChangeStatusDialog(id, status);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'assign',
                                      child: Row(
                                        children: [
                                          Icon(Icons.person_add_alt_1, size: 16, color: AppColors.ucPurple),
                                          SizedBox(width: 8),
                                          Text('Assign Partner'),
                                        ],
                                      ),
                                    ),
                                    const PopupMenuItem(
                                      value: 'status',
                                      child: Row(
                                        children: [
                                          Icon(Icons.swap_horiz, size: 16),
                                          SizedBox(width: 8),
                                          Text('Override Status'),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
