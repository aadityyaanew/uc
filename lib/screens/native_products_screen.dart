import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../data/uc_data.dart';
import '../state/app_state.dart';

class NativeProductsScreen extends StatelessWidget {
  final AppState state;

  const NativeProductsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final nativeServices = UCData.allServices.where((s) => s.categoryId.startsWith('native_')).toList();

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Banner for Native
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F0F0F), Color(0xFF282828)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.ucPurple,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'BY URBAN COMPANY',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'NATIVE SMART APPLIANCES',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Products engineered with zero maintenance philosophy. 2-year filter life, 10-year warranty, and instant app connectivity.',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              const Text(
                'Engineered Products',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ucBlack,
                ),
              ),
              const SizedBox(height: 14),

              ...nativeServices.map((product) {
                final qty = state.getQuantity(product.id);

                return Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.ucBorder),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image and Product title
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.network(
                              product.imageUrl,
                              width: 100,
                              height: 100,
                              cacheWidth: 200,
                              cacheHeight: 200,
                              fit: BoxFit.cover,
                              errorBuilder: (ctx, err, stack) => Container(
                                width: 100,
                                height: 100,
                                color: AppColors.ucLightGrey,
                                child: const Icon(Icons.devices, size: 40, color: AppColors.ucMediumGrey),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (product.discountText != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    margin: const EdgeInsets.only(bottom: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.ucPurpleLight,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      product.discountText!,
                                      style: const TextStyle(
                                        color: AppColors.ucPurple,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                Text(
                                  product.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ucBlack,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(Icons.star, size: 14, color: AppColors.ucStarYellow),
                                    const SizedBox(width: 3),
                                    Text('${product.rating}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                    const SizedBox(width: 3),
                                    Text('(${product.reviewsCount})', style: const TextStyle(fontSize: 11, color: AppColors.ucMediumGrey)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      currencyFormatter.format(product.price),
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                                    ),
                                    if (product.strikePrice != null) ...[
                                      const SizedBox(width: 8),
                                      Text(
                                        currencyFormatter.format(product.strikePrice),
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.ucMediumGrey,
                                          decoration: TextDecoration.lineThrough,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        product.description,
                        style: const TextStyle(fontSize: 12, color: AppColors.ucDarkGrey, height: 1.35),
                      ),
                      const SizedBox(height: 16),
                      // Action Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.build_circle_outlined, size: 16, color: AppColors.ucGreen),
                              const SizedBox(width: 6),
                              Text(
                                product.duration,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.ucGreen),
                              ),
                            ],
                          ),
                          if (qty == 0)
                            ElevatedButton(
                              onPressed: () => state.addToCart(product),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.ucBlack,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              child: const Text('Order Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            )
                          else
                            Container(
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.ucPurpleLight,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.ucPurple),
                              ),
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove, size: 16, color: AppColors.ucPurple),
                                    onPressed: () => state.removeFromCart(product),
                                  ),
                                  Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.ucPurple)),
                                  IconButton(
                                    icon: const Icon(Icons.add, size: 16, color: AppColors.ucPurple),
                                    onPressed: () => state.addToCart(product),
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
            ],
          ),
        ),
      ),
    );
  }
}
