
class Order {
  final String id;
  final String userId;
  final String vendorId;
  final String vendorName;
  final List<OrderItem> items;
  final double subtotal;
  final double discountAmount;
  final double deliveryFee;
  final double totalAmount;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime? scheduledPickupTime;
  final String? notes;
  final String? paymentMethod;
  final String? paymentId;

  Order({
    required this.id,
    required this.userId,
    required this.vendorId,
    required this.vendorName,
    required this.items,
    required this.subtotal,
    this.discountAmount = 0.0,
    this.deliveryFee = 0.0,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    this.scheduledPickupTime,
    this.notes,
    this.paymentMethod,
    this.paymentId,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      userId: json['userId'],
      vendorId: json['vendorId'],
      vendorName: json['vendorName'],
      items: (json['items'] as List?)
          ?.map((e) => OrderItem.fromJson(e))
          .toList() ?? [],
      subtotal: json['subtotal']?.toDouble() ?? 0.0,
      discountAmount: json['discountAmount']?.toDouble() ?? 0.0,
      deliveryFee: json['deliveryFee']?.toDouble() ?? 0.0,
      totalAmount: json['totalAmount']?.toDouble() ?? 0.0,
      status: OrderStatus.values.firstWhere(
        (e) => e.toString() == 'OrderStatus.${json['status']}',
      ),
      createdAt: DateTime.parse(json['createdAt']),
      scheduledPickupTime: json['scheduledPickupTime'] != null
          ? DateTime.parse(json['scheduledPickupTime'])
          : null,
      notes: json['notes'],
      paymentMethod: json['paymentMethod'],
      paymentId: json['paymentId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'vendorId': vendorId,
      'vendorName': vendorName,
      'items': items.map((e) => e.toJson()).toList(),
      'subtotal': subtotal,
      'discountAmount': discountAmount,
      'deliveryFee': deliveryFee,
      'totalAmount': totalAmount,
      'status': status.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'scheduledPickupTime': scheduledPickupTime?.toIso8601String(),
      'notes': notes,
      'paymentMethod': paymentMethod,
      'paymentId': paymentId,
    };
  }
}

class OrderItem {
  final String menuItemId;
  final String name;
  final double price;
  final int quantity;
  final String? specialInstructions;

  OrderItem({
    required this.menuItemId,
    required this.name,
    required this.price,
    required this.quantity,
    this.specialInstructions,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      menuItemId: json['menuItemId'],
      name: json['name'],
      price: json['price']?.toDouble() ?? 0.0,
      quantity: json['quantity'] ?? 1,
      specialInstructions: json['specialInstructions'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'menuItemId': menuItemId,
      'name': name,
      'price': price,
      'quantity': quantity,
      'specialInstructions': specialInstructions,
    };
  }
}

enum OrderStatus {
  placed,
  accepted,
  preparing,
  ready,
  completed,
  cancelled,
}
