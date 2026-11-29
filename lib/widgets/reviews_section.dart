import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class ReviewsSection extends StatelessWidget {
  const ReviewsSection({super.key});

  static const List<Map<String, dynamic>> _reviews = [
    {
      'name': 'Pooja Sharma',
      'location': 'Indiranagar, Bengaluru',
      'service': 'Intense cleaning (2 bathrooms)',
      'rating': 5.0,
      'date': '2 days ago',
      'comment': 'The professional arrived on time with industrial grade machines and hospital chemicals. Both bathrooms look sparkling new and smell great!',
    },
    {
      'name': 'Vikram Mehra',
      'location': 'Sector 48, Gurugram',
      'service': 'AC Power Jet Servicing (Split)',
      'rating': 5.0,
      'date': 'Yesterday',
      'comment': 'Used pressure jet pump to thoroughly clean the cooling coils. Cooling restored to 100%. Transparent pricing with zero surprise charges.',
    },
    {
      'name': 'Sneha Rao',
      'location': 'Bandra West, Mumbai',
      'service': 'Spatula Waxing & Facial Glow',
      'rating': 4.9,
      'date': '3 days ago',
      'comment': 'Best salon at home experience. Complete disposable single-use kit, sanitized foldout bed and great massage pressure. Highly recommend!',
    },
    {
      'name': 'Rahul Verma',
      'location': 'Hitec City, Hyderabad',
      'service': 'Haircut for Men & Beard Styling',
      'rating': 5.0,
      'date': '1 week ago',
      'comment': 'Gave an awesome fade and beard shape. Cleaned up every single hair drop with their vacuum afterwards. Super hygienic!',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Real Reviews from Verified Customers',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ucBlack,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.star, size: 16, color: AppColors.ucStarYellow),
                    SizedBox(width: 4),
                    Text(
                      '4.8 rating across 15M+ reviews',
                      style: TextStyle(fontSize: 13, color: AppColors.ucMediumGrey, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        SizedBox(
          height: 190,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _reviews.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, idx) {
              final r = _reviews[idx];
              return Container(
                width: 320,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.ucBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Avatar, Name, Verified Tick & Rating
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.ucPurpleLight,
                          child: Text(
                            r['name'][0],
                            style: const TextStyle(
                              color: AppColors.ucPurple,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    r['name'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: AppColors.ucBlack,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.verified, size: 14, color: AppColors.ucGreen),
                                ],
                              ),
                              Text(
                                r['location'],
                                style: const TextStyle(fontSize: 10, color: AppColors.ucMediumGrey),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.ucGreenLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star, size: 12, color: AppColors.ucGreen),
                              const SizedBox(width: 2),
                              Text(
                                '${r['rating']}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.ucGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Service tag
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.ucLightGrey,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        r['service'],
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ucDarkGrey,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Comment text
                    Expanded(
                      child: Text(
                        r['comment'],
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.ucDarkGrey,
                          height: 1.35,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
