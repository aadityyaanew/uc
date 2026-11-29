import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/models.dart';
import '../data/uc_data.dart';
import '../state/app_state.dart';

class CategoryGrid extends StatelessWidget {
  final AppState state;
  final Function(CategoryItem) onCategoryTap;

  const CategoryGrid({
    super.key,
    required this.state,
    required this.onCategoryTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'What are you looking for?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.ucBlack,
                letterSpacing: -0.3,
              ),
            ),
            if (state.selectedCategory != null)
              TextButton(
                onPressed: () => state.selectCategory(null),
                child: const Text(
                  'Clear Filter',
                  style: TextStyle(
                    color: AppColors.ucPurple,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),

        // Grid of Categories
        LayoutBuilder(
          builder: (context, constraints) {
            final double itemWidth = isDesktop ? 120 : (constraints.maxWidth - 32) / 4;

            return Wrap(
              spacing: 10,
              runSpacing: 14,
              alignment: WrapAlignment.start,
              children: UCData.categories.map((cat) {
                final isSelected = state.selectedCategory?.id == cat.id;

                return InkWell(
                  onTap: () => onCategoryTap(cat),
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: itemWidth,
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.ucPurpleLight : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.ucPurple : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Icon / Image Box with Badge
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              height: 64,
                              width: 64,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.ucCardBg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.ucBorder, width: 0.8),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  cat.imageUrl,
                                  fit: BoxFit.contain,
                                  cacheWidth: 128,
                                  cacheHeight: 128,
                                  errorBuilder: (ctx, err, stack) => Icon(
                                    _getFallbackIcon(cat.id),
                                    size: 32,
                                    color: AppColors.ucPurple,
                                  ),
                                ),
                              ),
                            ),
                            // Badge pill
                            if (cat.badge != null)
                              Positioned(
                                top: -6,
                                right: -6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: cat.badge == 'New' ? AppColors.ucPink : AppColors.ucPurple,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    cat.badge!,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Title
                        Text(
                          cat.title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? AppColors.ucPurple : AppColors.ucBlack,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  IconData _getFallbackIcon(String catId) {
    if (catId.contains('salon') || catId.contains('women')) return Icons.face_retouching_natural;
    if (catId.contains('men')) return Icons.face;
    if (catId.contains('clean')) return Icons.cleaning_services_outlined;
    if (catId.contains('appliance') || catId.contains('ac')) return Icons.ac_unit_outlined;
    if (catId.contains('electric') || catId.contains('plumber')) return Icons.handyman_outlined;
    if (catId.contains('water') || catId.contains('purifier')) return Icons.water_drop_outlined;
    if (catId.contains('lock')) return Icons.lock_outline;
    return Icons.build_circle_outlined;
  }
}
