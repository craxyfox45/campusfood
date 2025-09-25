import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/order_provider.dart';
import '../../constants/app_theme.dart';
import '../../constants/app_constants.dart';
import '../../models/order.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppConstants.mediumAnimation,
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic));
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text('Order Tracking'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.white,
        elevation: 0,
      ),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, child) {
          // Get the most recent order (assuming it's the one being tracked)
          final orders = orderProvider.orders;
          if (orders.isEmpty) {
            return const Center(
              child: Text('No orders found'),
            );
          }
          
          final order = orders.first; // Most recent order
          
          return FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Order Summary Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  order.vendorName,
                                  style: AppTheme.headingSmall,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(order.status).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _getStatusLabel(order.status),
                                    style: AppTheme.bodySmall.copyWith(
                                      color: _getStatusColor(order.status),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: 8),
                            
                            Text(
                              'Order #${order.id}',
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppTheme.mediumGrey,
                              ),
                            ),
                            
                            const SizedBox(height: 8),
                            
                            Text(
                              'Placed on ${DateFormat('MMM dd, yyyy at h:mm a').format(order.createdAt)}',
                              style: AppTheme.bodySmall.copyWith(
                                color: AppTheme.mediumGrey,
                              ),
                            ),
                  
                            if (order.scheduledPickupTime != null) ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.schedule,
                                    size: 16,
                                    color: AppTheme.primaryBlue,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Scheduled for ${DateFormat('MMM dd, h:mm a').format(order.scheduledPickupTime!)}',
                                    style: AppTheme.bodySmall.copyWith(
                                      color: AppTheme.primaryBlue,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Order Items
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Order Items',
                              style: AppTheme.headingSmall,
                            ),
                            const SizedBox(height: 16),
                            
                            ...order.items.map((item) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppTheme.lightGrey,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.restaurant,
                                      color: AppTheme.mediumGrey,
                                    ),
                                  ),
                                  
                                  const SizedBox(width: 12),
                                  
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          style: AppTheme.bodyMedium.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        if (item.specialInstructions != null && 
                                            item.specialInstructions!.isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            'Note: ${item.specialInstructions}',
                                            style: AppTheme.bodySmall.copyWith(
                                              color: AppTheme.mediumGrey,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  
                                  Text(
                                    '${item.quantity}x',
                                    style: AppTheme.bodyMedium.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            )),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Order Progress
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Order Progress',
                              style: AppTheme.headingSmall,
                            ),
                            const SizedBox(height: 16),
                            
                            _OrderProgressIndicator(order: order),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Estimated Time
                    if (order.status != OrderStatus.completed && 
                        order.status != OrderStatus.cancelled)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryBlue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: const Icon(
                                  Icons.access_time,
                                  color: AppTheme.primaryBlue,
                                ),
                              ),
                              
                              const SizedBox(width: 16),
                              
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Estimated Ready Time',
                                      style: AppTheme.bodyMedium.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _getEstimatedTime(order),
                                      style: AppTheme.bodyLarge.copyWith(
                                        color: AppTheme.primaryBlue,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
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

  String _getStatusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.placed:
        return 'Order Placed';
      case OrderStatus.accepted:
        return 'Accepted';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.ready:
        return 'Ready for Pickup';
      case OrderStatus.completed:
        return 'Completed';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  String _getEstimatedTime(Order order) {
    final now = DateTime.now();
    final estimatedTime = now.add(const Duration(minutes: 20)); // Mock estimation
    
    return DateFormat('h:mm a').format(estimatedTime);
  }
}

class _OrderProgressIndicator extends StatelessWidget {
  final Order order;

  const _OrderProgressIndicator({required this.order});

  @override
  Widget build(BuildContext context) {
    final steps = [
      OrderStatus.placed,
      OrderStatus.accepted,
      OrderStatus.preparing,
      OrderStatus.ready,
      OrderStatus.completed,
    ];
    
    final currentIndex = steps.indexOf(order.status);
    
    return Column(
      children: steps.asMap().entries.map((entry) {
        final index = entry.key;
        final status = entry.value;
        final isCompleted = index <= currentIndex;
        final isCurrent = index == currentIndex;
        
        return Row(
          children: [
            // Step Circle
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isCompleted 
                    ? AppTheme.primaryBlue 
                    : AppTheme.lightGrey,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCompleted 
                      ? AppTheme.primaryBlue 
                      : AppTheme.mediumGrey,
                  width: 2,
                ),
              ),
              child: isCompleted
                  ? const Icon(
                      Icons.check,
                      size: 16,
                      color: AppTheme.white,
                    )
                  : isCurrent
                      ? Container(
                          margin: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppTheme.primaryBlue,
                            shape: BoxShape.circle,
                          ),
                        )
                      : null,
            ),
            
            const SizedBox(width: 12),
            
            // Step Label
            Expanded(
              child: Text(
                _getStepLabel(status),
                style: AppTheme.bodyMedium.copyWith(
                  color: isCompleted 
                      ? AppTheme.darkGrey 
                      : AppTheme.mediumGrey,
                  fontWeight: isCurrent 
                      ? FontWeight.w600 
                      : FontWeight.normal,
                ),
              ),
            ),
            
            // Step Time (if completed)
            if (isCompleted && status == order.status)
              Text(
                DateFormat('h:mm a').format(order.createdAt),
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.mediumGrey,
                ),
              ),
          ],
        );
      }).toList(),
    );
  }

  String _getStepLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.placed:
        return 'Order placed';
      case OrderStatus.accepted:
        return 'Order accepted by vendor';
      case OrderStatus.preparing:
        return 'Food is being prepared';
      case OrderStatus.ready:
        return 'Order is ready for pickup';
      case OrderStatus.completed:
        return 'Order completed';
      case OrderStatus.cancelled:
        return 'Order cancelled';
    }
  }
}
