class CategoryItem {
  final String id;
  final String title;
  final String imageUrl;
  final String? badge;
  final bool isLottie;
  final String description;

  const CategoryItem({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.badge,
    this.isLottie = false,
    this.description = '',
  });
}

class ServiceItem {
  final String id;
  final String name;
  final String categoryId;
  final double rating;
  final String reviewsCount;
  final String duration;
  final double price;
  final double? strikePrice;
  final String? discountText;
  final String imageUrl;
  final int? optionsCount;
  final String description;
  final List<String> includes;
  final bool isLuxe;

  const ServiceItem({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.rating,
    required this.reviewsCount,
    required this.duration,
    required this.price,
    this.strikePrice,
    this.discountText,
    required this.imageUrl,
    this.optionsCount,
    this.description = '',
    this.includes = const [],
    this.isLuxe = false,
  });

  bool get startsAt => optionsCount != null && optionsCount! > 0;
}

class CartItem {
  final ServiceItem service;
  int quantity;

  CartItem({
    required this.service,
    this.quantity = 1,
  });

  double get totalPrice => service.price * quantity;
}

class BannerItem {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String? tag;
  final String? actionText;

  const BannerItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.tag,
    this.actionText,
  });
}

class BookingItem {
  final String id;
  final ServiceItem service;
  final String date;
  final String timeSlot;
  final String status; // 'Confirmed', 'In Progress', 'Completed'
  final String professionalName;
  final double totalAmount;

  const BookingItem({
    required this.id,
    required this.service,
    required this.date,
    required this.timeSlot,
    required this.status,
    required this.professionalName,
    required this.totalAmount,
  });
}
