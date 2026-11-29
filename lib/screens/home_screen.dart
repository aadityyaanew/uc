import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/models.dart';
import '../data/uc_data.dart';
import '../state/app_state.dart';
import '../widgets/category_grid.dart';
import '../widgets/spotlight_banners.dart';
import '../widgets/service_card.dart';
import '../widgets/modals.dart';
import '../widgets/reviews_section.dart';
import '../widgets/app_footer.dart';

class HomeScreen extends StatelessWidget {
  final AppState state;

  const HomeScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Column(
        children: [
          // Main Body with 1200 max-width
          Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1200),
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 24 : 16,
                vertical: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Category Grid
                  RepaintBoundary(
                    child: CategoryGrid(
                      state: state,
                      onCategoryTap: (cat) {
                        if (state.selectedCategory?.id == cat.id) {
                          state.selectCategory(null);
                        } else {
                          state.selectCategory(cat);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 2. Spotlight Banners Carousel
                  const RepaintBoundary(
                    child: SpotlightBanners(),
                  ),
                  const SizedBox(height: 28),

                  // 3. Urban Company Trust & Promises Strip
                  RepaintBoundary(
                    child: _buildPromisesStrip(isDesktop),
                  ),
                  const SizedBox(height: 32),

                  // 4. Most Booked / Filtered Services Section
                  RepaintBoundary(
                    child: _buildServicesSection(context, isDesktop),
                  ),

                  // 5. Multi-Shelf Category Sections (Only when no search/category filter active)
                  if (state.selectedCategory == null && state.searchQuery.isEmpty) ...[
                    const SizedBox(height: 36),
                    RepaintBoundary(
                      child: _buildCategoryShelf(
                        context: context,
                        isDesktop: isDesktop,
                        title: 'Cleaning Essentials',
                        subtitle: 'For a fresh, spotless & sanitized home',
                        categoryId: 'cleaning_pest',
                      ),
                    ),
                    const SizedBox(height: 36),
                    RepaintBoundary(
                      child: _buildCategoryShelf(
                        context: context,
                        isDesktop: isDesktop,
                        title: "Women's Salon & Spa",
                        subtitle: 'Premium waxing, facials, manicure & relaxation',
                        categoryId: 'women_salon_spa',
                      ),
                    ),
                    const SizedBox(height: 36),
                    RepaintBoundary(
                      child: _buildCategoryShelf(
                        context: context,
                        isDesktop: isDesktop,
                        title: "Men's Grooming & Massage",
                        subtitle: 'Precision haircut, beard styling & pain relief',
                        categoryId: 'men_salon_massage',
                      ),
                    ),
                    const SizedBox(height: 36),
                    RepaintBoundary(
                      child: _buildCategoryShelf(
                        context: context,
                        isDesktop: isDesktop,
                        title: 'Appliance Repair & Service',
                        subtitle: 'AC power jet cleaning, repair & diagnostic checks',
                        categoryId: 'ac_appliance',
                      ),
                    ),
                    const SizedBox(height: 48),

                    // 6. Real Customer Reviews & Ratings Carousel
                    const RepaintBoundary(
                      child: ReviewsSection(),
                    ),
                  ],

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),

          // 7. Full Desktop & Mobile Urban Company Footer
          const RepaintBoundary(
            child: AppFooter(),
          ),
          const SizedBox(height: 80), // extra padding for bottom bar & floating cart
        ],
      ),
    );
  }

  Widget _buildPromisesStrip(bool isDesktop) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.ucCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.ucBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.verified, color: AppColors.ucPurple, size: 20),
              SizedBox(width: 8),
              Text(
                'UC Promise',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.ucBlack,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            children: UCData.ucPromises.map((p) {
              return SizedBox(
                width: isDesktop ? 260 : double.infinity,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.ucPurpleLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.check_circle_outline,
                        color: AppColors.ucPurple,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p['title']!,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ucBlack,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            p['desc']!,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.ucMediumGrey,
                              height: 1.25,
                            ),
                          ),
                        ],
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
  }

  Widget _buildServicesSection(BuildContext context, bool isDesktop) {
    final services = state.filteredServices;
    final title = state.selectedCategory != null
        ? state.selectedCategory!.title
        : (state.searchQuery.isNotEmpty ? 'Search Results' : 'Most Booked Services');

    final subtitle = state.selectedCategory != null
        ? state.selectedCategory!.description
        : 'Trusted by millions of happy homes across India';

    if (services.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              const Icon(Icons.search_off, size: 48, color: AppColors.ucMediumGrey),
              const SizedBox(height: 12),
              Text(
                'No services found for "${state.searchQuery}"',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 6),
              const Text(
                'Try searching for "AC", "Cleaning", or "Salon"',
                style: TextStyle(color: AppColors.ucMediumGrey, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ucBlack,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: AppColors.ucMediumGrey),
                ),
              ],
            ),
            if (state.selectedCategory == null && state.searchQuery.isEmpty)
              TextButton(
                onPressed: () {},
                child: const Row(
                  children: [
                    Text(
                      'See all',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.ucPurple,
                        fontSize: 13,
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios, size: 10, color: AppColors.ucPurple),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),

        _buildServicesLayout(context, isDesktop, services.take(6).toList()),
      ],
    );
  }

  Widget _buildCategoryShelf({
    required BuildContext context,
    required bool isDesktop,
    required String title,
    required String subtitle,
    required String categoryId,
  }) {
    final shelfServices = UCData.allServices.where((s) => s.categoryId == categoryId).toList();
    if (shelfServices.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ucBlack,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: AppColors.ucMediumGrey),
                ),
              ],
            ),
            TextButton(
              onPressed: () {
                final cat = UCData.categories.firstWhere(
                  (c) => c.id == categoryId,
                  orElse: () => UCData.categories.first,
                );
                state.selectCategory(cat);
              },
              child: const Row(
                children: [
                  Text(
                    'See all',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.ucPurple,
                      fontSize: 13,
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, size: 10, color: AppColors.ucPurple),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        _buildServicesLayout(context, isDesktop, shelfServices.take(4).toList()),
      ],
    );
  }

  Widget _buildServicesLayout(BuildContext context, bool isDesktop, List<ServiceItem> items) {
    if (isDesktop) {
      final rows = <Widget>[];
      for (int i = 0; i < items.length; i += 2) {
        final item1 = items[i];
        final item2 = (i + 1 < items.length) ? items[i + 1] : null;
        rows.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ServiceCard(
                  service: item1,
                  state: state,
                  onTap: () => Modals.showServiceDetail(context, item1, state),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: item2 != null
                    ? ServiceCard(
                        service: item2,
                        state: state,
                        onTap: () => Modals.showServiceDetail(context, item2, state),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );
        if (i + 2 < items.length) {
          rows.add(const SizedBox(height: 16));
        }
      }
      return Column(children: rows);
    } else {
      final widgets = <Widget>[];
      for (int i = 0; i < items.length; i++) {
        widgets.add(
          ServiceCard(
            service: items[i],
            state: state,
            onTap: () => Modals.showServiceDetail(context, items[i], state),
          ),
        );
        if (i + 1 < items.length) {
          widgets.add(const SizedBox(height: 14));
        }
      }
      return Column(children: widgets);
    }
  }
}
