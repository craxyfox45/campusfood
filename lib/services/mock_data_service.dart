import '../models/vendor.dart';
import '../models/menu_item.dart';
import '../models/order.dart';
import '../models/transaction.dart';

class MockDataService {
  static final List<Vendor> _vendors = [
    Vendor(
      id: '1',
      name: 'Campus Cafe',
      description: 'Fresh coffee, sandwiches, and light meals',
      imageUrl: 'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=400',
      location: 'Building A, Ground Floor',
      isOpen: true,
      rating: 4.5,
      reviewCount: 128,
      categories: [FoodCategory.fastFood, FoodCategory.beverages, FoodCategory.breakfast],
      phone: '+1-555-0101',
      email: 'campus.cafe@university.edu',
      operatingHours: ['7:00 AM - 10:00 PM'],
      deliveryFee: 0.0,
      estimatedPrepTime: 15,
    ),
    Vendor(
      id: '2',
      name: 'Healthy Bites',
      description: 'Nutritious salads, wraps, and smoothies',
      imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400',
      location: 'Building B, 2nd Floor',
      isOpen: true,
      rating: 4.8,
      reviewCount: 95,
      categories: [FoodCategory.healthy, FoodCategory.vegetarian, FoodCategory.lunch],
      phone: '+1-555-0102',
      email: 'healthy.bites@university.edu',
      operatingHours: ['8:00 AM - 8:00 PM'],
      deliveryFee: 0.0,
      estimatedPrepTime: 20,
    ),
    Vendor(
      id: '3',
      name: 'Pizza Corner',
      description: 'Authentic Italian pizzas and pasta',
      imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ca4b?w=400',
      location: 'Building C, 1st Floor',
      isOpen: false,
      rating: 4.3,
      reviewCount: 203,
      categories: [FoodCategory.fastFood, FoodCategory.nonVegetarian, FoodCategory.dinner],
      phone: '+1-555-0103',
      email: 'pizza.corner@university.edu',
      operatingHours: ['11:00 AM - 11:00 PM'],
      deliveryFee: 2.0,
      estimatedPrepTime: 25,
    ),
    Vendor(
      id: '4',
      name: 'Sweet Treats',
      description: 'Desserts, cakes, and ice cream',
      imageUrl: 'https://images.unsplash.com/photo-1551024506-0bccd828d307?w=400',
      location: 'Building A, 3rd Floor',
      isOpen: true,
      rating: 4.6,
      reviewCount: 87,
      categories: [FoodCategory.desserts, FoodCategory.snacks],
      phone: '+1-555-0104',
      email: 'sweet.treats@university.edu',
      operatingHours: ['10:00 AM - 9:00 PM'],
      deliveryFee: 0.0,
      estimatedPrepTime: 10,
    ),
  ];

  static final List<MenuItem> _menuItems = [
    // Campus Cafe items
    MenuItem(
      id: '1',
      vendorId: '1',
      name: 'Cappuccino',
      description: 'Rich espresso with steamed milk foam',
      price: 4.50,
      imageUrl: 'https://images.unsplash.com/photo-1572442388796-11668a67e53d?w=300',
      categories: [FoodCategory.beverages],
      isAvailable: true,
      isVegetarian: true,
      preparationTime: 5,
      discountPercentage: 10.0,
    ),
    MenuItem(
      id: '2',
      vendorId: '1',
      name: 'Chicken Sandwich',
      description: 'Grilled chicken with lettuce, tomato, and mayo',
      price: 8.99,
      imageUrl: 'https://images.unsplash.com/photo-1539252554453-80ab65ce3586?w=300',
      categories: [FoodCategory.fastFood, FoodCategory.nonVegetarian],
      isAvailable: true,
      isVegetarian: false,
      preparationTime: 10,
      discountPercentage: 15.0,
    ),
    MenuItem(
      id: '3',
      vendorId: '1',
      name: 'Veggie Wrap',
      description: 'Fresh vegetables wrapped in tortilla',
      price: 6.99,
      imageUrl: 'https://images.unsplash.com/photo-1565299585323-38174c4aabaa?w=300',
      categories: [FoodCategory.healthy, FoodCategory.vegetarian],
      isAvailable: true,
      isVegetarian: true,
      preparationTime: 8,
      discountPercentage: 0.0,
    ),
    // Healthy Bites items
    MenuItem(
      id: '4',
      vendorId: '2',
      name: 'Caesar Salad',
      description: 'Fresh romaine lettuce with caesar dressing',
      price: 9.99,
      imageUrl: 'https://images.unsplash.com/photo-1546793665-c74683f339c1?w=300',
      categories: [FoodCategory.healthy, FoodCategory.vegetarian],
      isAvailable: true,
      isVegetarian: true,
      preparationTime: 12,
      discountPercentage: 20.0,
    ),
    MenuItem(
      id: '5',
      vendorId: '2',
      name: 'Green Smoothie',
      description: 'Spinach, banana, and apple smoothie',
      price: 5.99,
      imageUrl: 'https://images.unsplash.com/photo-1553530666-ba11a7da3888?w=300',
      categories: [FoodCategory.healthy, FoodCategory.beverages, FoodCategory.vegetarian],
      isAvailable: true,
      isVegetarian: true,
      preparationTime: 5,
      discountPercentage: 0.0,
    ),
    // Pizza Corner items
    MenuItem(
      id: '6',
      vendorId: '3',
      name: 'Margherita Pizza',
      description: 'Classic tomato, mozzarella, and basil',
      price: 12.99,
      imageUrl: 'https://images.unsplash.com/photo-1604382354936-07c5d9983bd3?w=300',
      categories: [FoodCategory.fastFood, FoodCategory.vegetarian],
      isAvailable: true,
      isVegetarian: true,
      preparationTime: 20,
      discountPercentage: 25.0,
    ),
    MenuItem(
      id: '7',
      vendorId: '3',
      name: 'Pepperoni Pizza',
      description: 'Spicy pepperoni with mozzarella cheese',
      price: 14.99,
      imageUrl: 'https://images.unsplash.com/photo-1628840042765-356cda07504e?w=300',
      categories: [FoodCategory.fastFood, FoodCategory.nonVegetarian],
      isAvailable: true,
      isVegetarian: false,
      preparationTime: 20,
      discountPercentage: 25.0,
    ),
    // Sweet Treats items
    MenuItem(
      id: '8',
      vendorId: '4',
      name: 'Chocolate Cake',
      description: 'Rich chocolate cake with chocolate frosting',
      price: 7.99,
      imageUrl: 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=300',
      categories: [FoodCategory.desserts],
      isAvailable: true,
      isVegetarian: true,
      preparationTime: 5,
      discountPercentage: 0.0,
    ),
    MenuItem(
      id: '9',
      vendorId: '4',
      name: 'Vanilla Ice Cream',
      description: 'Creamy vanilla ice cream',
      price: 3.99,
      imageUrl: 'https://images.unsplash.com/photo-1563805042-7684c019e1cb?w=300',
      categories: [FoodCategory.desserts],
      isAvailable: true,
      isVegetarian: true,
      preparationTime: 2,
      discountPercentage: 10.0,
    ),
  ];

  static final List<Order> _orders = [
    Order(
      id: '1',
      userId: 'user1',
      vendorId: '1',
      vendorName: 'Campus Cafe',
      items: [
        OrderItem(
          menuItemId: '1',
          name: 'Cappuccino',
          price: 4.50,
          quantity: 2,
        ),
        OrderItem(
          menuItemId: '2',
          name: 'Chicken Sandwich',
          price: 8.99,
          quantity: 1,
        ),
      ],
      subtotal: 17.99,
      discountAmount: 2.70,
      deliveryFee: 0.0,
      totalAmount: 15.29,
      status: OrderStatus.completed,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      paymentMethod: 'wallet',
    ),
    Order(
      id: '2',
      userId: 'user1',
      vendorId: '2',
      vendorName: 'Healthy Bites',
      items: [
        OrderItem(
          menuItemId: '4',
          name: 'Caesar Salad',
          price: 9.99,
          quantity: 1,
        ),
      ],
      subtotal: 9.99,
      discountAmount: 2.00,
      deliveryFee: 0.0,
      totalAmount: 7.99,
      status: OrderStatus.preparing,
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      paymentMethod: 'wallet',
    ),
  ];

  static final List<Transaction> _transactions = [
    Transaction(
      id: '1',
      userId: 'user1',
      type: TransactionType.topUp,
      amount: 100.0,
      description: 'Wallet top-up via UPI',
      timestamp: DateTime.now().subtract(const Duration(days: 7)),
    ),
    Transaction(
      id: '2',
      userId: 'user1',
      type: TransactionType.payment,
      amount: -15.29,
      description: 'Payment for Campus Cafe order',
      timestamp: DateTime.now().subtract(const Duration(days: 5)),
      orderId: '1',
    ),
    Transaction(
      id: '3',
      userId: 'user1',
      type: TransactionType.payment,
      amount: -7.99,
      description: 'Payment for Healthy Bites order',
      timestamp: DateTime.now().subtract(const Duration(days: 3)),
      orderId: '2',
    ),
    Transaction(
      id: '4',
      userId: 'user1',
      type: TransactionType.topUp,
      amount: 50.0,
      description: 'Wallet top-up via credit card',
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Transaction(
      id: '5',
      userId: 'user1',
      type: TransactionType.payment,
      amount: -22.50,
      description: 'Payment for Pizza Corner order',
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      orderId: '3',
    ),
    Transaction(
      id: '6',
      userId: 'user1',
      type: TransactionType.refund,
      amount: 7.99,
      description: 'Refund for cancelled order',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      orderId: '2',
    ),
    Transaction(
      id: '7',
      userId: 'user1',
      type: TransactionType.payment,
      amount: -8.75,
      description: 'Payment for Campus Cafe coffee',
      timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      orderId: '4',
    ),
  ];

  // Getters
  static List<Vendor> get vendors => _vendors;
  static List<MenuItem> get menuItems => _menuItems;
  static List<Order> get orders => _orders;
  static List<Transaction> get transactions => _transactions;

  // Methods
  static List<MenuItem> getMenuItemsByVendor(String vendorId) {
    return _menuItems.where((item) => item.vendorId == vendorId).toList();
  }

  static List<Order> getOrdersByUser(String userId) {
    return _orders.where((order) => order.userId == userId).toList();
  }

  static List<Transaction> getTransactionsByUser(String userId) {
    return _transactions.where((transaction) => transaction.userId == userId).toList();
  }

  static Vendor? getVendorById(String id) {
    try {
      return _vendors.firstWhere((vendor) => vendor.id == id);
    } catch (e) {
      return null;
    }
  }

  static MenuItem? getMenuItemById(String id) {
    try {
      return _menuItems.firstWhere((item) => item.id == id);
    } catch (e) {
      return null;
    }
  }

  // Additional methods for premium screens
  static List<Vendor> getVendors() {
    return _vendors;
  }

  static List<MenuItem> getMenuItems() {
    return _menuItems;
  }

  static List<Order> getOrders() {
    return _orders;
  }

  static List<Transaction> getTransactions() {
    return _transactions;
  }
}
