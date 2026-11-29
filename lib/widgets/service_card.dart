import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../models/models.dart';
import '../state/app_state.dart';

class ServiceCard extends StatefulWidget {
  final ServiceItem service;
  final AppState state;
  final VoidCallback? onTap;

  const ServiceCard({
    super.key,
    required this.service,
    required this.state,
    this.onTap,
  });

  @override
  State<ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<ServiceCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final state = widget.state;
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final quantity = state.getQuantity(service.id);

    return RepaintBoundary(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(0, _isHovered ? -2 : 0, 0),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isHovered ? AppColors.ucPurple.withOpacity(0.3) : AppColors.ucBorder,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHovered
                    ? Colors.black.withOpacity(0.08)
                    : Colors.black.withOpacity(0.02),
                blurRadius: _isHovered ? 12 : 6,
                offset: Offset(0, _isHovered ? 4 : 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Left Content: Title, Rating, Duration, Price
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Luxe Badge if any
                  if (service.isLuxe)
                    Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4AF37).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFFD4AF37), width: 0.5),
                      ),
                      child: const Text(
                        'LUXE EXPERIENCE',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF8A6D1C),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),

                  // Title
                  Text(
                    service.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ucBlack,
                      height: 1.25,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),

                  // Rating & Duration row
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: AppColors.ucStarYellow),
                      const SizedBox(width: 3),
                      Text(
                        '${service.rating}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ucBlack,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '(${service.reviewsCount})',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.ucMediumGrey,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text('•', style: TextStyle(color: AppColors.ucMediumGrey)),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          service.duration,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ucMediumGrey,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Price & Strike-through Price & Discount
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      if (service.startsAt)
                        const Text(
                          'Starts at ',
                          style: TextStyle(fontSize: 11, color: AppColors.ucMediumGrey),
                        ),
                      Text(
                        currencyFormatter.format(service.price),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ucBlack,
                        ),
                      ),
                      if (service.strikePrice != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          currencyFormatter.format(service.strikePrice),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.ucMediumGrey,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                      if (service.discountText != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          service.discountText!,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ucGreen,
                          ),
                        ),
                      ],
                    ],
                  ),

                  // Options Count / Includes preview
                  if (service.optionsCount != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        '${service.optionsCount} customized options',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.ucPurple,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 14),

            // Right Image + Add/Stepper Button
            Column(
              children: [
                Stack(
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.none,
                  children: [
                    // Service Image
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: AppColors.ucCardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.ucBorder),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          service.imageUrl,
                          fit: BoxFit.cover,
                          cacheWidth: 200,
                          cacheHeight: 200,
                          errorBuilder: (ctx, err, stack) => const Icon(
                            Icons.home_repair_service_outlined,
                            size: 36,
                            color: AppColors.ucMediumGrey,
                          ),
                        ),
                      ),
                    ),

                    // Add Button / Stepper (Positioned overlapping bottom of image)
                    Positioned(
                      bottom: -14,
                      child: Container(
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.ucPurple, width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.ucPurple.withOpacity(0.15),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: quantity == 0
                            ? InkWell(
                                onTap: () => state.addToCart(service),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 22),
                                  alignment: Alignment.center,
                                  child: const Text(
                                    'ADD',
                                    style: TextStyle(
                                      color: AppColors.ucPurple,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove, size: 14, color: AppColors.ucPurple),
                                    onPressed: () => state.removeFromCart(service),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(minWidth: 28, minHeight: 32),
                                  ),
                                  Text(
                                    '$quantity',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                      color: AppColors.ucPurple,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add, size: 14, color: AppColors.ucPurple),
                                    onPressed: () => state.addToCart(service),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(minWidth: 28, minHeight: 32),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ],
        ),
      ),
    ),
  ),
);
}
}
