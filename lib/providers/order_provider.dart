import 'package:flutter/foundation.dart';
import '../models/order.dart';
import '../models/transaction.dart';
import '../services/mock_data_service.dart';

class OrderProvider with ChangeNotifier {
  final List<Order> _orders = [];
  final List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _error;

  List<Order> get orders => _orders;
  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Initialize with mock data
  void initialize() {
    _orders.addAll(MockDataService.orders);
    _transactions.addAll(MockDataService.transactions);
    notifyListeners();
  }

  // Get orders by user
  List<Order> getOrdersByUser(String userId) {
    return _orders.where((order) => order.userId == userId).toList();
  }

  // Get transactions by user
  List<Transaction> getTransactionsByUser(String userId) {
    return _transactions.where((transaction) => transaction.userId == userId).toList();
  }

  // Add new transaction
  void addTransaction(Transaction transaction) {
    _transactions.add(transaction);
    notifyListeners();
  }

  // Get order by ID
  Order? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  // Place new order
  Future<bool> placeOrder({
    required String userId,
    required String vendorId,
    required String vendorName,
    required List<Map<String, dynamic>> items,
    required double subtotal,
    required double discountAmount,
    required double deliveryFee,
    required double totalAmount,
    String? notes,
    DateTime? scheduledPickupTime,
    String paymentMethod = 'wallet',
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      // Create new order
      final newOrder = Order(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        vendorId: vendorId,
        vendorName: vendorName,
        items: items.map((item) => OrderItem.fromJson(item)).toList(),
        subtotal: subtotal,
        discountAmount: discountAmount,
        deliveryFee: deliveryFee,
        totalAmount: totalAmount,
        status: OrderStatus.placed,
        createdAt: DateTime.now(),
        scheduledPickupTime: scheduledPickupTime,
        notes: notes,
        paymentMethod: paymentMethod,
        paymentId: DateTime.now().millisecondsSinceEpoch.toString(),
      );

      // Add order to list
      _orders.insert(0, newOrder);

      // Create transaction record
      final transaction = Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        type: TransactionType.payment,
        amount: -totalAmount,
        description: 'Payment for order #${newOrder.id}',
        timestamp: DateTime.now(),
        orderId: newOrder.id,
      );

      _transactions.insert(0, transaction);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to place order. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update order status (for vendors)
  Future<bool> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      final orderIndex = _orders.indexWhere((order) => order.id == orderId);
      if (orderIndex >= 0) {
        final order = _orders[orderIndex];
        _orders[orderIndex] = Order(
          id: order.id,
          userId: order.userId,
          vendorId: order.vendorId,
          vendorName: order.vendorName,
          items: order.items,
          subtotal: order.subtotal,
          discountAmount: order.discountAmount,
          deliveryFee: order.deliveryFee,
          totalAmount: order.totalAmount,
          status: newStatus,
          createdAt: order.createdAt,
          scheduledPickupTime: order.scheduledPickupTime,
          notes: order.notes,
          paymentMethod: order.paymentMethod,
          paymentId: order.paymentId,
        );
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update order status. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Get orders by vendor
  List<Order> getOrdersByVendor(String vendorId) {
    return _orders.where((order) => order.vendorId == vendorId).toList();
  }

  // Get pending orders for vendor
  List<Order> getPendingOrdersForVendor(String vendorId) {
    return _orders.where((order) => 
      order.vendorId == vendorId && 
      (order.status == OrderStatus.placed || order.status == OrderStatus.accepted)
    ).toList();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
