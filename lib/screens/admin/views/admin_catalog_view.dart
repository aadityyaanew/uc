import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../models/models.dart';
import '../../../data/uc_data.dart';
import '../../../services/admin_service.dart';

class AdminCatalogView extends StatefulWidget {
  final AdminService adminService;

  const AdminCatalogView({
    super.key,
    required this.adminService,
  });

  @override
  State<AdminCatalogView> createState() => _AdminCatalogViewState();
}

class _AdminCatalogViewState extends State<AdminCatalogView> {
  String _selectedCategoryId = 'all';

  void _showAddOrEditServiceDialog([ServiceItem? existing]) {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final priceController = TextEditingController(text: existing != null ? existing.price.toStringAsFixed(0) : '');
    final strikePriceController = TextEditingController(text: existing?.strikePrice != null ? existing!.strikePrice!.toStringAsFixed(0) : '');
    final durationController = TextEditingController(text: existing?.duration ?? '45 mins');
    final descController = TextEditingController(text: existing?.description ?? '');
    String categoryId = existing?.categoryId ?? UCData.categories.first.id;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            existing != null ? 'Edit Service' : 'Add New Service',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 440,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Category', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: categoryId,
                    items: UCData.categories.map((c) {
                      return DropdownMenuItem(value: c.id, child: Text(c.title));
                    }).toList(),
                    onChanged: (val) => setDialogState(() => categoryId = val!),
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text('Service Name', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      hintText: 'e.g. Deep Home Cleaning',
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Price (₹)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            const SizedBox(height: 6),
                            TextField(
                              controller: priceController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: '499',
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Original Price (₹)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            const SizedBox(height: 6),
                            TextField(
                              controller: strikePriceController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: '699',
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text('Estimated Duration', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: durationController,
                    decoration: InputDecoration(
                      hintText: 'e.g. 60 mins',
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text('Short Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: descController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Includes sanitization, dusting, vacuuming...',
                      contentPadding: const EdgeInsets.all(12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.ucPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                final name = nameController.text.trim();
                final price = double.tryParse(priceController.text.trim()) ?? 0.0;
                final strikePrice = double.tryParse(strikePriceController.text.trim());
                if (name.isEmpty || price <= 0) return;

                final serviceItem = ServiceItem(
                  id: existing?.id ?? 'srv_${DateTime.now().millisecondsSinceEpoch}',
                  name: name,
                  categoryId: categoryId,
                  rating: existing?.rating ?? 4.85,
                  reviewsCount: existing?.reviewsCount ?? '1k+ reviews',
                  duration: durationController.text.trim(),
                  price: price,
                  strikePrice: strikePrice,
                  discountText: strikePrice != null && strikePrice > price
                      ? '${(((strikePrice - price) / strikePrice) * 100).round()}% OFF'
                      : null,
                  imageUrl: existing?.imageUrl ?? '',
                  description: descController.text.trim(),
                );

                await widget.adminService.saveCatalogService(serviceItem);
                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(existing != null ? 'Service updated successfully!' : 'New service added to catalog!'),
                      backgroundColor: AppColors.ucGreen,
                    ),
                  );
                }
              },
              child: Text(existing != null ? 'Save Changes' : 'Add Service'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ServiceItem>>(
      stream: widget.adminService.streamCatalogServices(),
      builder: (context, snapshot) {
        // Fallback to static services if Firestore is still empty
        final firestoreServices = snapshot.data ?? [];
        final effectiveServices = firestoreServices.isNotEmpty ? firestoreServices : UCData.allServices;

        final filteredServices = _selectedCategoryId == 'all'
            ? effectiveServices
            : effectiveServices.where((s) => s.categoryId == _selectedCategoryId).toList();

        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar
              Row(
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Services & Catalog Manager',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.ucBlack),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Create, modify pricing, or remove services from the active platform',
                        style: TextStyle(fontSize: 12, color: AppColors.ucMediumGrey),
                      ),
                    ],
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.ucPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onPressed: () => _showAddOrEditServiceDialog(),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add New Service', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Category filter pills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('All Categories'),
                      selected: _selectedCategoryId == 'all',
                      onSelected: (_) => setState(() => _selectedCategoryId = 'all'),
                      selectedColor: AppColors.ucPurpleLight,
                      checkmarkColor: AppColors.ucPurple,
                    ),
                    const SizedBox(width: 8),
                    ...UCData.categories.map((cat) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(cat.title),
                          selected: _selectedCategoryId == cat.id,
                          onSelected: (_) => setState(() => _selectedCategoryId = cat.id),
                          selectedColor: AppColors.ucPurpleLight,
                          checkmarkColor: AppColors.ucPurple,
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Service Cards Grid
              Expanded(
                child: filteredServices.isEmpty
                    ? const Center(child: Text('No services found in this category.'))
                    : GridView.builder(
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 360,
                          mainAxisExtent: 220,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        itemCount: filteredServices.length,
                        itemBuilder: (ctx, index) {
                          final s = filteredServices[index];
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.ucBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            s.name,
                                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '⏱ ${s.duration}  •  ★ ${s.rating}',
                                            style: const TextStyle(fontSize: 12, color: AppColors.ucMediumGrey),
                                          ),
                                        ],
                                      ),
                                    ),
                                    PopupMenuButton<String>(
                                      onSelected: (val) {
                                        if (val == 'edit') {
                                          _showAddOrEditServiceDialog(s);
                                        } else if (val == 'delete') {
                                          widget.adminService.deleteCatalogService(s.id);
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(value: 'edit', child: Text('Edit Service')),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Text('Delete', style: TextStyle(color: Colors.red)),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                if (s.description.isNotEmpty)
                                  Text(
                                    s.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12, color: AppColors.ucMediumGrey),
                                  ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Text(
                                      '₹${s.price.toInt()}',
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.ucBlack),
                                    ),
                                    if (s.strikePrice != null) ...[
                                      const SizedBox(width: 8),
                                      Text(
                                        '₹${s.strikePrice!.toInt()}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.ucMediumGrey,
                                          decoration: TextDecoration.lineThrough,
                                        ),
                                      ),
                                    ],
                                    const Spacer(),
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.ucPurple),
                                      onPressed: () => _showAddOrEditServiceDialog(s),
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
