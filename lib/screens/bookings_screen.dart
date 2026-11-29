import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../models/models.dart';
import '../state/app_state.dart';

class BookingsScreen extends StatefulWidget {
  final AppState state;

  const BookingsScreen({super.key, required this.state});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final bookings = widget.state.bookings;
    final upcoming = bookings.where((b) => b.status != 'Completed').toList();
    final history = bookings.where((b) => b.status == 'Completed').toList();

    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 800),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Bookings',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: AppColors.ucBlack,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: AppColors.ucLightGrey,
                borderRadius: BorderRadius.circular(10),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: AppColors.ucBlack,
                unselectedLabelColor: AppColors.ucMediumGrey,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                tabs: [
                  Tab(text: 'Upcoming (${upcoming.length})'),
                  Tab(text: 'History (${history.length})'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildBookingsList(upcoming, currencyFormatter, isUpcoming: true),
                  _buildBookingsList(history, currencyFormatter, isUpcoming: false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingsList(List<BookingItem> items, NumberFormat formatter, {required bool isUpcoming}) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.calendar_today, size: 54, color: AppColors.ucMediumGrey),
            const SizedBox(height: 14),
            Text(
              isUpcoming ? 'No upcoming bookings' : 'No past bookings found',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Book professional home services with guaranteed quality.',
              style: TextStyle(color: AppColors.ucMediumGrey, fontSize: 13),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => widget.state.setActiveTab(0),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.ucPurple,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Explore Services', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      physics: const ClampingScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (ctx, idx) {
        final b = items[idx];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.ucBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top status & booking ID
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Booking ID: ${b.id}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.ucMediumGrey),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: b.status == 'Confirmed' ? AppColors.ucGreenLight : AppColors.ucLightGrey,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      b.status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: b.status == 'Confirmed' ? AppColors.ucGreen : AppColors.ucDarkGrey,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),

              // Service Name & Image
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      b.service.imageUrl,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => Container(
                        width: 56,
                        height: 56,
                        color: AppColors.ucLightGrey,
                        child: const Icon(Icons.handyman, color: AppColors.ucMediumGrey),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.service.name,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.ucBlack),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.access_time, size: 13, color: AppColors.ucMediumGrey),
                            const SizedBox(width: 4),
                            Text(
                              '${b.date} • ${b.timeSlot}',
                              style: const TextStyle(fontSize: 12, color: AppColors.ucDarkGrey, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Professional info
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.ucLightGrey,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person, size: 16, color: AppColors.ucPurple),
                    const SizedBox(width: 6),
                    Text(
                      'Partner: ${b.professionalName}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.ucBlack),
                    ),
                    const Spacer(),
                    Text(
                      formatter.format(b.totalAmount),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.ucBlack),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Action buttons
              Row(
                children: [
                  if (isUpcoming) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          widget.state.cancelBooking(b.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Booking has been cancelled.')),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Cancel Booking', style: TextStyle(fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Tracking professional live location...')),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.ucPurple,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Track Partner', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ] else ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          widget.state.addToCart(b.service);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Service added to cart!')),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.ucPurple,
                          side: const BorderSide(color: AppColors.ucPurple),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Book Again', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
