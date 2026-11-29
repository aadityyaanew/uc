import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../models/models.dart';
import '../data/uc_data.dart';
import '../state/app_state.dart';

class Modals {
  // 1. Location Picker
  static void showLocationPicker(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Material(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Select Service Location',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ucBlack,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Current Location button
                InkWell(
                  onTap: () {
                    state.setLocation('Current Location (Detected)');
                    Navigator.pop(ctx);
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.ucPurpleLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.my_location, color: AppColors.ucPurple, size: 20),
                        SizedBox(width: 10),
                        Text(
                          'Use Current Location',
                          style: TextStyle(
                            color: AppColors.ucPurple,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Available Areas',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ucMediumGrey,
                  ),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: UCData.availableLocations.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, idx) {
                      final loc = UCData.availableLocations[idx];
                      final isSelected = state.selectedLocation == loc;

                      return Material(
                        color: Colors.transparent,
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            Icons.location_city,
                            color: isSelected ? AppColors.ucPurple : AppColors.ucMediumGrey,
                            size: 20,
                          ),
                          title: Text(
                            loc,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              color: isSelected ? AppColors.ucPurple : AppColors.ucBlack,
                            ),
                          ),
                          trailing: isSelected
                              ? const Icon(Icons.check, color: AppColors.ucPurple, size: 20)
                              : null,
                          onTap: () {
                            state.setLocation(loc);
                            Navigator.pop(ctx);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 2. Service Details Modal
  static void showServiceDetail(BuildContext context, ServiceItem service, AppState state) {
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final qty = state.getQuantity(service.id);

          return Material(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            clipBehavior: Clip.antiAlias,
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.85,
              ),
              child: Column(
              children: [
                // Image Header with close button
                Stack(
                  children: [
                    Container(
                      height: 220,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: AppColors.ucCardBg,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                        child: Image.network(
                          service.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => const Icon(
                            Icons.home_repair_service,
                            size: 64,
                            color: AppColors.ucMediumGrey,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 14,
                      right: 14,
                      child: CircleAvatar(
                        backgroundColor: Colors.white,
                        radius: 18,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.close, color: AppColors.ucBlack, size: 20),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ),
                    ),
                  ],
                ),

                // Details Content
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(
                        service.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ucBlack,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Rating & Duration
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.ucCardBg,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.ucBorder),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star, size: 14, color: AppColors.ucStarYellow),
                                const SizedBox(width: 4),
                                Text(
                                  '${service.rating}',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '(${service.reviewsCount})',
                                  style: const TextStyle(fontSize: 11, color: AppColors.ucMediumGrey),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Row(
                            children: [
                              const Icon(Icons.timer_outlined, size: 14, color: AppColors.ucMediumGrey),
                              const SizedBox(width: 4),
                              Text(
                                service.duration,
                                style: const TextStyle(fontSize: 12, color: AppColors.ucMediumGrey, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Price Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            currencyFormatter.format(service.price),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColors.ucBlack,
                            ),
                          ),
                          if (service.strikePrice != null) ...[
                            const SizedBox(width: 8),
                            Text(
                              currencyFormatter.format(service.strikePrice),
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.ucMediumGrey,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                          if (service.discountText != null) ...[
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.ucGreenLight,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                service.discountText!,
                                style: const TextStyle(
                                  color: AppColors.ucGreen,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 8),

                      // Description
                      const Text(
                        'Description',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        service.description.isNotEmpty
                            ? service.description
                            : 'Professional verified service delivered at home with complete satisfaction guarantee.',
                        style: const TextStyle(fontSize: 13, color: AppColors.ucDarkGrey, height: 1.4),
                      ),
                      const SizedBox(height: 16),

                      // What's Included
                      const Text(
                        'What is included',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      ...(service.includes.isNotEmpty
                              ? service.includes
                              : [
                                  'Background-verified professional',
                                  'Standard tools & equipment included',
                                  'Post-service cleanup',
                                  '30-day rework warranty',
                                ])
                          .map(
                        (inc) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle, size: 16, color: AppColors.ucGreen),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  inc,
                                  style: const TextStyle(fontSize: 13, color: AppColors.ucDarkGrey),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom Action Bar
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: AppColors.ucBorder)),
                  ),
                  child: SafeArea(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Total Price', style: TextStyle(fontSize: 11, color: AppColors.ucMediumGrey)),
                            Text(
                              currencyFormatter.format(service.price * (qty > 0 ? qty : 1)),
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                        if (qty == 0)
                          ElevatedButton(
                            onPressed: () {
                              state.addToCart(service);
                              setModalState(() {});
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.ucPurple,
                              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text(
                              'Add to Cart',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          )
                        else
                          Container(
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.ucPurpleLight,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.ucPurple),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove, size: 18, color: AppColors.ucPurple),
                                  onPressed: () {
                                    state.removeFromCart(service);
                                    setModalState(() {});
                                  },
                                ),
                                Text(
                                  '$qty',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: AppColors.ucPurple,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add, size: 18, color: AppColors.ucPurple),
                                  onPressed: () {
                                    state.addToCart(service);
                                    setModalState(() {});
                                  },
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

  // 3. Checkout Modal
  static void showCheckoutModal(BuildContext context, AppState state) {
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    String selectedDate = 'Today, 29 Nov';
    String selectedSlot = '05:00 PM - 06:00 PM';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final items = state.cartList;
          final itemTotal = state.totalCartAmount;
          const serviceFee = 49.0;
          const memberDiscount = 50.0;
          final finalPayable = (itemTotal + serviceFee - memberDiscount).clamp(0.0, 999999.0);

          return Material(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            clipBehavior: Clip.antiAlias,
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              child: Column(
              children: [
                // Modal Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Your Cart & Schedule',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.ucBlack),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // Cart Items
                      const Text(
                        'Selected Services',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.ucMediumGrey),
                      ),
                      const SizedBox(height: 10),
                      ...items.map((cartItem) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      cartItem.service.name,
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${currencyFormatter.format(cartItem.service.price)} x ${cartItem.quantity}',
                                      style: const TextStyle(fontSize: 12, color: AppColors.ucMediumGrey),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    currencyFormatter.format(cartItem.totalPrice),
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: AppColors.ucLightGrey,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.remove, size: 14),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(minWidth: 26),
                                          onPressed: () {
                                            state.removeFromCart(cartItem.service);
                                            setSheetState(() {});
                                          },
                                        ),
                                        Text(
                                          '${cartItem.quantity}',
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.add, size: 14),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(minWidth: 26),
                                          onPressed: () {
                                            state.addToCart(cartItem.service);
                                            setSheetState(() {});
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                      const Divider(height: 24),

                      // Select Date
                      const Text(
                        'Select Service Date',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.ucBlack),
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            'Today, 29 Nov',
                            'Tomorrow, 30 Nov',
                            'Mon, 01 Dec',
                            'Tue, 02 Dec',
                          ].map((d) {
                            final isSel = selectedDate == d;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(d),
                                selected: isSel,
                                selectedColor: AppColors.ucPurple,
                                labelStyle: TextStyle(
                                  color: isSel ? Colors.white : AppColors.ucBlack,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                                onSelected: (sel) {
                                  if (sel) setSheetState(() => selectedDate = d);
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Select Time Slot
                      const Text(
                        'Select Arrival Slot',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.ucBlack),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          '09:00 AM - 10:00 AM',
                          '11:30 AM - 12:30 PM',
                          '02:00 PM - 03:00 PM',
                          '05:00 PM - 06:00 PM',
                          '07:30 PM - 08:30 PM',
                        ].map((s) {
                          final isSel = selectedSlot == s;
                          return ChoiceChip(
                            label: Text(s),
                            selected: isSel,
                            selectedColor: AppColors.ucPurple,
                            labelStyle: TextStyle(
                              color: isSel ? Colors.white : AppColors.ucBlack,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                            onSelected: (sel) {
                              if (sel) setSheetState(() => selectedSlot = s);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      // Address info box
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.ucLightGrey,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.location_on, color: AppColors.ucPurple, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Delivery Address', style: TextStyle(fontSize: 11, color: AppColors.ucMediumGrey)),
                                  Text(state.selectedLocation, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => Modals.showLocationPicker(context, state),
                              child: const Text('Change', style: TextStyle(color: AppColors.ucPurple)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Bill Details
                      const Text(
                        'Payment Summary',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.ucBlack),
                      ),
                      const SizedBox(height: 8),
                      _billRow('Item Total', currencyFormatter.format(itemTotal)),
                      _billRow('Taxes & Convenience Fee', currencyFormatter.format(serviceFee)),
                      _billRow('UC Plus Member Discount', '-${currencyFormatter.format(memberDiscount)}', isGreen: true),
                      const Divider(height: 16),
                      _billRow(
                        'Total Amount',
                        currencyFormatter.format(finalPayable),
                        isBold: true,
                        fontSize: 16,
                      ),
                    ],
                  ),
                ),

                // Book Now Button
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: AppColors.ucBorder)),
                  ),
                  child: SafeArea(
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          state.bookCurrentCart(
                            date: selectedDate,
                            timeSlot: selectedSlot,
                            address: state.selectedLocation,
                          );
                          Navigator.pop(ctx);
                          _showSuccessDialog(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.ucPurple,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text(
                          'Confirm & Book Service',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

  static Widget _billRow(String title, String val, {bool isGreen = false, bool isBold = false, double fontSize = 13}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
              color: isBold ? AppColors.ucBlack : AppColors.ucDarkGrey,
            ),
          ),
          Text(
            val,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
              color: isGreen ? AppColors.ucGreen : (isBold ? AppColors.ucBlack : AppColors.ucDarkGrey),
            ),
          ),
        ],
      ),
    );
  }

  static void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.ucGreenLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle, color: AppColors.ucGreen, size: 48),
            ),
            const SizedBox(height: 16),
            const Text(
              'Booking Confirmed!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.ucBlack),
            ),
            const SizedBox(height: 8),
            const Text(
              'A top-rated verified professional has been assigned to your service request.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.ucMediumGrey),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.ucPurple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('View in Bookings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
