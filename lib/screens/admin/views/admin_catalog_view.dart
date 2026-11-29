import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../data/uc_data.dart';

class AdminCatalogView extends StatelessWidget {
  const AdminCatalogView({super.key});

  @override
  Widget build(BuildContext context) {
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
}
