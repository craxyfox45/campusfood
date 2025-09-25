import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_theme.dart';
import '../models/order.dart';

class OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback? onTap;

  const OrderCard({
    super.key,
    required this.order,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    order.vendorName,
                    style: AppTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor().withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getStatusLabel(),
                      style: AppTheme.bodySmall.copyWith(
                        color: _getStatusColor(),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 8),
              
              // Order ID and Date
              Row(
                children: [
                  Text(
                    'Order #${order.id}',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.mediumGrey,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    DateFormat('MMM dd, h:mm a').format(order.createdAt),
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.mediumGrey,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Items
              ...order.items.take(2).map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Text(
                      '${item.quantity}x ',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.mediumGrey,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        item.name,
                        style: AppTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              )),
              
              if (order.items.length > 2) ...[
                Text(
                  '+${order.items.length - 2} more items',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.mediumGrey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              
              const Divider(),
              
              // Total and Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total: ${NumberFormat.currency(symbol: '\$').format(order.totalAmount)}',
                    style: AppTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  
                  Row(
                    children: [
                      if (order.status == OrderStatus.placed ||
                          order.status == OrderStatus.accepted) ...[
                        TextButton(
                          onPressed: () {
                            // Cancel order
                          },
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: 8),
                      ],
                      
                      if (order.status == OrderStatus.ready) ...[
                        ElevatedButton(
                          onPressed: () {
                            // Mark as completed
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.successGreen,
                          ),
                          child: const Text('Picked Up'),
                        ),
                      ],
                      
                      if (order.status == OrderStatus.completed) ...[
                        OutlinedButton(
                          onPressed: () {
                            // Rate order
                          },
                          child: const Text('Rate'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (order.status) {
      case OrderStatus.placed:
        return AppTheme.warningOrange;
      case OrderStatus.accepted:
        return AppTheme.primaryBlue;
      case OrderStatus.preparing:
        return AppTheme.warningOrange;
      case OrderStatus.ready:
        return AppTheme.successGreen;
      case OrderStatus.completed:
        return AppTheme.successGreen;
      case OrderStatus.cancelled:
        return AppTheme.errorRed;
    }
  }

  String _getStatusLabel() {
    switch (order.status) {
      case OrderStatus.placed:
        return 'Placed';
      case OrderStatus.accepted:
        return 'Accepted';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.ready:
        return 'Ready';
      case OrderStatus.completed:
        return 'Completed';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}
