import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../services/admin_service.dart';

class AdminBookingsView extends StatelessWidget {
  final AdminService adminService;

  const AdminBookingsView({
    super.key,
    required this.adminService,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: adminService.streamAllBookings(),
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
                        adminService.updateBookingStatus(id, newStatus);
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
}
