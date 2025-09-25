class Transaction {
  final String id;
  final String userId;
  final TransactionType type;
  final double amount;
  final String description;
  final DateTime timestamp;
  final String? orderId;
  final TransactionStatus status;

  Transaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.description,
    required this.timestamp,
    this.orderId,
    this.status = TransactionStatus.completed,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      userId: json['userId'],
      type: TransactionType.values.firstWhere(
        (e) => e.toString() == 'TransactionType.${json['type']}',
      ),
      amount: json['amount']?.toDouble() ?? 0.0,
      description: json['description'],
      timestamp: DateTime.parse(json['timestamp']),
      orderId: json['orderId'],
      status: TransactionStatus.values.firstWhere(
        (e) => e.toString() == 'TransactionStatus.${json['status']}',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'type': type.toString().split('.').last,
      'amount': amount,
      'description': description,
      'timestamp': timestamp.toIso8601String(),
      'orderId': orderId,
      'status': status.toString().split('.').last,
    };
  }
}

enum TransactionType {
  topUp,
  payment,
  refund,
  bonus,
}

enum TransactionStatus {
  pending,
  completed,
  failed,
}
