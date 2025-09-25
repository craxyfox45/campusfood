import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../providers/order_provider.dart';
import '../../theme/premium_theme.dart';
import '../../widgets/premium/premium_card.dart';
import '../../widgets/premium/premium_button.dart';
import '../../models/order.dart';
import 'premium_home_screen.dart';

class PremiumOrderTrackingScreen extends StatefulWidget {
  const PremiumOrderTrackingScreen({super.key});

  @override
  State<PremiumOrderTrackingScreen> createState() => _PremiumOrderTrackingScreenState();
}

class _PremiumOrderTrackingScreenState extends State<PremiumOrderTrackingScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: PremiumTheme.mediumAnimation,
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
      backgroundColor: PremiumTheme.lightGrey,
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, child) {
          final orders = orderProvider.orders;
          if (orders.isEmpty) {
            return _buildNoOrders();
          }

          // Get the most recent order
          final latestOrder = orders.first;

          return FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: CustomScrollView(
                slivers: [
                  // Premium App Bar
                  _buildSliverAppBar(latestOrder),
                  
                  // Order Tracking Content
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        // Order Status Card
                        _buildOrderStatusCard(latestOrder),
                        
                        const SizedBox(height: PremiumTheme.spacingL),
                        
                        // Order Details
                        _buildOrderDetailsCard(latestOrder),
                        
                        const SizedBox(height: PremiumTheme.spacingL),
                        
                        // Tracking Timeline
                        _buildTrackingTimeline(latestOrder),
                        
                        const SizedBox(height: PremiumTheme.spacingL),
                        
                        // Estimated Time
                        _buildEstimatedTimeCard(latestOrder),
                        
                        const SizedBox(height: PremiumTheme.spacingL),
                        
                        // Action Buttons
                        _buildActionButtons(latestOrder),
                        
                        const SizedBox(height: PremiumTheme.spacingXL),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNoOrders() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(PremiumTheme.spacingXL),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: PremiumTheme.lightGrey,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.receipt_long_outlined,
                    size: 60,
                    color: PremiumTheme.mediumGrey,
                  ),
                ).animate().scale(
                  delay: const Duration(milliseconds: 200),
                  duration: PremiumTheme.mediumAnimation,
                ),
                
                const SizedBox(height: PremiumTheme.spacingXL),
                
                Text(
                  'No Orders Yet',
                  style: PremiumTheme.headlineMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: PremiumTheme.darkGrey,
                  ),
                ).animate().fadeIn(
                  delay: const Duration(milliseconds: 400),
                ),
                
                const SizedBox(height: PremiumTheme.spacingM),
                
                Text(
                  'Your order history will appear here once you place an order.',
                  style: PremiumTheme.bodyLarge.copyWith(
                    color: PremiumTheme.mediumGrey,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(
                  delay: const Duration(milliseconds: 600),
                ),
                
                const SizedBox(height: PremiumTheme.spacingXL),
                
                PremiumButton(
                  text: 'Browse Vendors',
                  type: PremiumButtonType.primary,
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PremiumHomeScreen(),
                      ),
                      (route) => route.isFirst,
                    );
                  },
                  icon: Icons.restaurant,
                ).animate().slideY(
                  delay: const Duration(milliseconds: 800),
                  begin: 0.3,
                  end: 0,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSliverAppBar(Order order) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: PremiumTheme.primaryBlue,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: PremiumTheme.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'Order Tracking',
        style: PremiumTheme.titleLarge.copyWith(
          color: PremiumTheme.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                PremiumTheme.primaryBlue,
                PremiumTheme.primaryBlue.withOpacity(0.8),
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(
                left: PremiumTheme.spacingL,
                right: PremiumTheme.spacingL,
                top: 60,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.receipt_long,
                    color: PremiumTheme.white,
                    size: 24,
                  ),
                  const SizedBox(width: PremiumTheme.spacingS),
                  Text(
                    'Order #${order.id.substring(order.id.length - 6)}',
                    style: PremiumTheme.titleMedium.copyWith(
                      color: PremiumTheme.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: PremiumTheme.spacingM,
                      vertical: PremiumTheme.spacingS,
                    ),
                    decoration: BoxDecoration(
                      color: PremiumTheme.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                    ),
                    child: Text(
                      '₹${order.totalAmount.toStringAsFixed(2)}',
                      style: PremiumTheme.titleMedium.copyWith(
                        color: PremiumTheme.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderStatusCard(Order order) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getStatusIcon(order.status),
                  color: _getStatusColor(order.status),
                  size: 24,
                ),
                const SizedBox(width: PremiumTheme.spacingS),
                Text(
                  'Order Status',
                  style: PremiumTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: PremiumTheme.spacingM),
            
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(PremiumTheme.spacingM),
              decoration: BoxDecoration(
                color: _getStatusColor(order.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                border: Border.all(
                  color: _getStatusColor(order.status).withOpacity(0.3),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    _getStatusText(order.status),
                    style: PremiumTheme.titleLarge.copyWith(
                      color: _getStatusColor(order.status),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: PremiumTheme.spacingS),
                  Text(
                    _getStatusDescription(order.status),
                    style: PremiumTheme.bodyMedium.copyWith(
                      color: PremiumTheme.mediumGrey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderDetailsCard(Order order) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Details',
              style: PremiumTheme.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: PremiumTheme.spacingM),
            
            // Vendor Info
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: PremiumTheme.primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                  ),
                  child: Icon(
                    Icons.restaurant,
                    color: PremiumTheme.primaryBlue,
                    size: 24,
                  ),
                ),
                const SizedBox(width: PremiumTheme.spacingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.vendorName,
                        style: PremiumTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Order placed at ${DateFormat('h:mm a').format(order.createdAt)}',
                        style: PremiumTheme.bodySmall.copyWith(
                          color: PremiumTheme.mediumGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: PremiumTheme.spacingM),
            const Divider(),
            const SizedBox(height: PremiumTheme.spacingM),
            
            // Order Items
            ...order.items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: PremiumTheme.spacingS),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${item.quantity}x ${item.name}',
                      style: PremiumTheme.bodyMedium,
                    ),
                  ),
                  Text(
                    '₹${(item.price * item.quantity).toStringAsFixed(2)}',
                    style: PremiumTheme.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )),
            
            const SizedBox(height: PremiumTheme.spacingM),
            const Divider(),
            const SizedBox(height: PremiumTheme.spacingM),
            
            // Order Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Amount',
                  style: PremiumTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '₹${order.totalAmount.toStringAsFixed(2)}',
                  style: PremiumTheme.titleMedium.copyWith(
                    color: PremiumTheme.primaryBlue,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackingTimeline(Order order) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Timeline',
              style: PremiumTheme.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: PremiumTheme.spacingM),
            
            _buildTimelineItem(
              'Order Placed',
              'Your order has been placed successfully',
              order.createdAt,
              true,
              true,
            ),
            
            _buildTimelineItem(
              'Order Confirmed',
              'Restaurant has confirmed your order',
              order.status.index >= OrderStatus.accepted.index 
                  ? order.createdAt.add(const Duration(minutes: 2))
                  : null,
              order.status.index >= OrderStatus.accepted.index,
              order.status.index >= OrderStatus.accepted.index,
            ),
            
            _buildTimelineItem(
              'Preparing',
              'Your order is being prepared',
              order.status.index >= OrderStatus.preparing.index 
                  ? order.createdAt.add(const Duration(minutes: 5))
                  : null,
              order.status.index >= OrderStatus.preparing.index,
              order.status.index >= OrderStatus.preparing.index,
            ),
            
            _buildTimelineItem(
              'Ready for Pickup',
              'Your order is ready for pickup',
              order.status.index >= OrderStatus.ready.index 
                  ? order.createdAt.add(const Duration(minutes: 15))
                  : null,
              order.status.index >= OrderStatus.ready.index,
              order.status.index >= OrderStatus.ready.index,
            ),
            
            _buildTimelineItem(
              'Completed',
              'Order has been completed',
              order.status == OrderStatus.completed 
                  ? order.createdAt.add(const Duration(minutes: 20))
                  : null,
              order.status == OrderStatus.completed,
              order.status == OrderStatus.completed,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(
    String title,
    String description,
    DateTime? timestamp,
    bool isCompleted,
    bool isActive,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PremiumTheme.spacingM),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline Indicator
          Column(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: isCompleted 
                      ? PremiumTheme.successGreen
                      : isActive 
                          ? PremiumTheme.primaryBlue
                          : PremiumTheme.lightGrey,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isCompleted 
                        ? PremiumTheme.successGreen
                        : isActive 
                            ? PremiumTheme.primaryBlue
                            : PremiumTheme.mediumGrey,
                    width: 2,
                  ),
                ),
                child: isCompleted 
                    ? const Icon(
                        Icons.check,
                        color: PremiumTheme.white,
                        size: 12,
                      )
                    : isActive
                        ? Container(
                            margin: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: PremiumTheme.primaryBlue,
                              shape: BoxShape.circle,
                            ),
                          )
                        : null,
              ),
              if (!isCompleted && !isActive)
                Container(
                  width: 2,
                  height: 40,
                  color: PremiumTheme.lightGrey,
                ),
            ],
          ),
          
          const SizedBox(width: PremiumTheme.spacingM),
          
          // Timeline Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: PremiumTheme.titleSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isCompleted 
                        ? PremiumTheme.successGreen
                        : isActive 
                            ? PremiumTheme.primaryBlue
                            : PremiumTheme.mediumGrey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: PremiumTheme.bodySmall.copyWith(
                    color: PremiumTheme.mediumGrey,
                  ),
                ),
                if (timestamp != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('h:mm a').format(timestamp),
                    style: PremiumTheme.labelSmall.copyWith(
                      color: PremiumTheme.mediumGrey,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstimatedTimeCard(Order order) {
    final estimatedTime = _getEstimatedTime(order.status);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  color: PremiumTheme.warningOrange,
                  size: 24,
                ),
                const SizedBox(width: PremiumTheme.spacingS),
                Text(
                  'Estimated Time',
                  style: PremiumTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: PremiumTheme.spacingM),
            
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(PremiumTheme.spacingM),
              decoration: BoxDecoration(
                color: PremiumTheme.warningOrange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
              ),
              child: Column(
                children: [
                  Text(
                    estimatedTime,
                    style: PremiumTheme.headlineMedium.copyWith(
                      color: PremiumTheme.warningOrange,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: PremiumTheme.spacingS),
                  Text(
                    _getEstimatedTimeDescription(order.status),
                    style: PremiumTheme.bodyMedium.copyWith(
                      color: PremiumTheme.mediumGrey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(Order order) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: Column(
        children: [
          // Contact Vendor Button
          PremiumButton(
            text: 'Contact Vendor',
            type: PremiumButtonType.outline,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Contacting vendor...'),
                  backgroundColor: PremiumTheme.primaryBlue,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                  ),
                ),
              );
            },
            icon: Icons.phone,
            isFullWidth: true,
          ),
          
          const SizedBox(height: PremiumTheme.spacingM),
          
          // Back to Home Button
          PremiumButton(
            text: 'Back to Home',
            type: PremiumButtonType.primary,
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const PremiumHomeScreen(),
                ),
                (route) => route.isFirst,
              );
            },
            icon: Icons.home,
            isFullWidth: true,
          ),
        ],
      ),
    );
  }

  IconData _getStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.placed:
        return Icons.shopping_bag;
      case OrderStatus.accepted:
        return Icons.check_circle;
      case OrderStatus.preparing:
        return Icons.restaurant;
      case OrderStatus.ready:
        return Icons.done_all;
      case OrderStatus.completed:
        return Icons.check_circle_outline;
      case OrderStatus.cancelled:
        return Icons.cancel;
    }
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.placed:
        return PremiumTheme.primaryBlue;
      case OrderStatus.accepted:
        return PremiumTheme.successGreen;
      case OrderStatus.preparing:
        return PremiumTheme.warningOrange;
      case OrderStatus.ready:
        return PremiumTheme.successGreen;
      case OrderStatus.completed:
        return PremiumTheme.successGreen;
      case OrderStatus.cancelled:
        return PremiumTheme.errorRed;
    }
  }

  String _getStatusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.placed:
        return 'Order Placed';
      case OrderStatus.accepted:
        return 'Order Confirmed';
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

  String _getStatusDescription(OrderStatus status) {
    switch (status) {
      case OrderStatus.placed:
        return 'Your order has been placed and is waiting for confirmation';
      case OrderStatus.accepted:
        return 'Restaurant has confirmed your order and will start preparing soon';
      case OrderStatus.preparing:
        return 'Your delicious food is being prepared with care';
      case OrderStatus.ready:
        return 'Your order is ready! Please come and pick it up';
      case OrderStatus.completed:
        return 'Order has been completed successfully';
      case OrderStatus.cancelled:
        return 'Your order has been cancelled';
    }
  }

  String _getEstimatedTime(OrderStatus status) {
    switch (status) {
      case OrderStatus.placed:
        return '15-20 min';
      case OrderStatus.accepted:
        return '12-15 min';
      case OrderStatus.preparing:
        return '8-10 min';
      case OrderStatus.ready:
        return 'Ready Now!';
      case OrderStatus.completed:
        return 'Completed';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  String _getEstimatedTimeDescription(OrderStatus status) {
    switch (status) {
      case OrderStatus.placed:
        return 'Estimated time until your order is ready';
      case OrderStatus.accepted:
        return 'Estimated time until your order is ready';
      case OrderStatus.preparing:
        return 'Estimated time until your order is ready';
      case OrderStatus.ready:
        return 'Your order is ready for pickup';
      case OrderStatus.completed:
        return 'Order has been completed';
      case OrderStatus.cancelled:
        return 'Order has been cancelled';
    }
  }
}
