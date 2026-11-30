import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../data/uc_data.dart';
import '../services/firebase_service.dart';

class AppState extends ChangeNotifier {
  // Navigation
  int _activeTabIndex = 0;
  int get activeTabIndex => _activeTabIndex;

  void setActiveTab(int index) {
    _activeTabIndex = index;
    notifyListeners();
  }

  // User Profile & Authentication State
  String? _userUid;
  String _userName = 'Guest User';
  String _userEmail = '';
  String _userPhone = '';
  bool _isAuthenticated = false;

  String? get userUid => _userUid;
  String get userName => _userName;
  String get userEmail => _userEmail;
  String get userPhone => _userPhone;
  bool get isAuthenticated => _isAuthenticated;

  void setCurrentUser({
    required String name,
    required String uid,
    String email = '',
    String phone = '',
  }) {
    _userName = name;
    _userEmail = email;
    _userPhone = phone;
    _userUid = uid;
    _isAuthenticated = true;
    notifyListeners();
  }

  void logout() {
    _userUid = null;
    _userName = 'Guest User';
    _userEmail = '';
    _userPhone = '';
    _isAuthenticated = false;
    FirebaseService().signOut();
    notifyListeners();
  }

  // Location
  String _selectedLocation = 'Indiranagar, Bengaluru';
  String get selectedLocation => _selectedLocation;

  void setLocation(String loc) {
    _selectedLocation = loc;
    notifyListeners();
  }

  // Active Category Filter
  CategoryItem? _selectedCategory;
  CategoryItem? get selectedCategory => _selectedCategory;

  void selectCategory(CategoryItem? cat) {
    _selectedCategory = cat;
    notifyListeners();
  }

  // Live Search Query
  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Cart
  final Map<String, CartItem> _cartItems = {};
  List<CartItem> get cartList => _cartItems.values.toList();
  bool get isCartEmpty => _cartItems.isEmpty;

  int get totalCartItemsCount =>
      _cartItems.values.fold(0, (sum, item) => sum + item.quantity);

  double get totalCartAmount =>
      _cartItems.values.fold(0.0, (sum, item) => sum + item.totalPrice);

  int getQuantity(String serviceId) {
    return _cartItems[serviceId]?.quantity ?? 0;
  }

  void addToCart(ServiceItem service) {
    if (_cartItems.containsKey(service.id)) {
      _cartItems[service.id]!.quantity += 1;
    } else {
      _cartItems[service.id] = CartItem(service: service, quantity: 1);
    }
    notifyListeners();
  }

  void removeFromCart(ServiceItem service) {
    if (_cartItems.containsKey(service.id)) {
      if (_cartItems[service.id]!.quantity > 1) {
        _cartItems[service.id]!.quantity -= 1;
      } else {
        _cartItems.remove(service.id);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  // Bookings
  final List<BookingItem> _bookings = List.from(UCData.initialBookings);
  List<BookingItem> get bookings => List.unmodifiable(_bookings);

  void bookCurrentCart({
    required String date,
    required String timeSlot,
    required String address,
  }) {
    if (_cartItems.isEmpty) return;
    for (final item in _cartItems.values) {
      final newBooking = BookingItem(
        id: 'UC-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        service: item.service,
        date: date,
        timeSlot: timeSlot,
        status: 'Confirmed',
        professionalName: 'Assigned Partner (4.9★)',
        totalAmount: item.totalPrice,
      );

      _bookings.insert(0, newBooking);

      // Sync to Firestore Database
      FirebaseService().saveBookingToFirestore(newBooking, _userUid);
    }
    _cartItems.clear();
    _activeTabIndex = 1; // switch to Bookings tab!
    notifyListeners();
  }

  void cancelBooking(String id) {
    _bookings.removeWhere((b) => b.id == id);
    notifyListeners();
  }

  // Filtered Services
  List<ServiceItem> get filteredServices {
    List<ServiceItem> list = UCData.allServices;
    if (_selectedCategory != null) {
      list = list.where((s) => s.categoryId == _selectedCategory!.id).toList();
    }
    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list
          .where((s) =>
              s.name.toLowerCase().contains(q) ||
              s.description.toLowerCase().contains(q) ||
              s.categoryId.toLowerCase().contains(q))
          .toList();
    }
    return list;
  }
}
