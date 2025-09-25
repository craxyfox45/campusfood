import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/menu_item.dart';

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];
  String? _selectedVendorId;

  List<CartItem> get items => _items;
  String? get selectedVendorId => _selectedVendorId;
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => _items.fold(0.0, (sum, item) => sum + item.totalPrice);
  double get totalDiscount => _items.fold(0.0, (sum, item) {
    return sum + (item.menuItem.price - item.menuItem.discountedPrice) * item.quantity;
  });
  double get total => subtotal;

  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;

  // Add item to cart
  void addItem(MenuItem menuItem, {int quantity = 1, String? specialInstructions}) {
    // Check if vendor is different
    if (_selectedVendorId != null && _selectedVendorId != menuItem.vendorId) {
      // Clear cart if different vendor
      clearCart();
    }

    _selectedVendorId = menuItem.vendorId;

    // Check if item already exists
    final existingIndex = _items.indexWhere(
      (item) => item.menuItem.id == menuItem.id && 
                item.specialInstructions == specialInstructions,
    );

    if (existingIndex >= 0) {
      _items[existingIndex].quantity += quantity;
    } else {
      _items.add(CartItem(
        menuItem: menuItem,
        quantity: quantity,
        specialInstructions: specialInstructions,
      ));
    }
    notifyListeners();
  }

  // Remove item from cart
  void removeItem(String menuItemId, {String? specialInstructions}) {
    _items.removeWhere(
      (item) => item.menuItem.id == menuItemId && 
                item.specialInstructions == specialInstructions,
    );
    
    // Clear vendor selection if cart is empty
    if (_items.isEmpty) {
      _selectedVendorId = null;
    }
    
    notifyListeners();
  }

  // Update item quantity
  void updateQuantity(String menuItemId, int quantity, {String? specialInstructions}) {
    final index = _items.indexWhere(
      (item) => item.menuItem.id == menuItemId && 
                item.specialInstructions == specialInstructions,
    );

    if (index >= 0) {
      if (quantity <= 0) {
        removeItem(menuItemId, specialInstructions: specialInstructions);
      } else {
        _items[index].quantity = quantity;
        notifyListeners();
      }
    }
  }

  // Clear entire cart
  void clearCart() {
    _items.clear();
    _selectedVendorId = null;
    notifyListeners();
  }

  // Get items for specific vendor
  List<CartItem> getItemsForVendor(String vendorId) {
    return _items.where((item) => item.menuItem.vendorId == vendorId).toList();
  }

  // Check if cart has items from different vendors
  bool hasItemsFromDifferentVendor(String vendorId) {
    return _items.any((item) => item.menuItem.vendorId != vendorId);
  }

  // Get cart summary
  Map<String, dynamic> getCartSummary() {
    return {
      'itemCount': itemCount,
      'subtotal': subtotal,
      'totalDiscount': totalDiscount,
      'total': total,
      'vendorId': _selectedVendorId,
    };
  }
}
