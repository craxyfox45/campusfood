import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:provider/provider.dart';
import '../../theme/premium_theme.dart';
import '../../widgets/premium/premium_card.dart';
import '../../widgets/premium/premium_button.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/order.dart';
import 'premium_order_tracking_screen.dart';

class PremiumOrdersScreen extends StatefulWidget {
  const PremiumOrdersScreen({super.key});

  @override
  State<PremiumOrdersScreen> createState() => _PremiumOrdersScreenState();
}

class _PremiumOrdersScreenState extends State<PremiumOrdersScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  late TabController _tabController;
  int _selectedTabIndex = 0;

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
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _selectedTabIndex = _tabController.index;
      });
    });
    
    // Initialize order provider with mock data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      if (orderProvider.orders.isEmpty) {
        orderProvider.initialize();
      }
    });
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumTheme.lightGrey,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: CustomScrollView(
              slivers: [
                // App Bar
                _buildSliverAppBar(),
                
                // Tab Bar
                SliverToBoxAdapter(
                  child: _buildTabBar(),
                ),
                
                // Content
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height - 200,
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildActiveOrders(),
                        _buildPastOrders(),
                        _buildFavorites(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 100,
      floating: false,
      pinned: true,
      backgroundColor: PremiumTheme.white,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: PremiumTheme.primaryGradient,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(PremiumTheme.spacingL),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'My Orders',
                        style: PremiumTheme.titleLarge.copyWith(
                          color: PremiumTheme.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Track your orders & reorder favorites',
                        style: PremiumTheme.bodyMedium.copyWith(
                          color: PremiumTheme.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: PremiumTheme.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: PremiumTheme.white.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.receipt_long,
                      color: PremiumTheme.white,
                      size: 24,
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

  Widget _buildTabBar() {
    return Container(
      color: PremiumTheme.white,
      child: TabBar(
        controller: _tabController,
        indicatorColor: PremiumTheme.primaryBlue,
        indicatorWeight: 3,
        labelColor: PremiumTheme.primaryBlue,
        unselectedLabelColor: PremiumTheme.mediumGrey,
        labelStyle: PremiumTheme.labelLarge.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: PremiumTheme.labelLarge.copyWith(
          fontWeight: FontWeight.w400,
        ),
        tabs: const [
          Tab(text: 'Active'),
          Tab(text: 'Past'),
          Tab(text: 'Favorites'),
        ],
      ),
    );
  }

  Widget _buildActiveOrders() {
    return Consumer2<OrderProvider, AuthProvider>(
      builder: (context, orderProvider, authProvider, child) {
        final user = authProvider.currentUser;
        if (user == null) {
          return _buildEmptyState(
            'Please Login First',
            'You need to be logged in to view your orders',
            Icons.person_off,
          );
        }

        final orders = orderProvider.getOrdersByUser(user.id)
            .where((order) => order.status == OrderStatus.placed ||
                             order.status == OrderStatus.accepted ||
                             order.status == OrderStatus.preparing)
            .toList();
        
        if (orders.isEmpty) {
          return _buildEmptyState(
            'No Active Orders',
            'You don\'t have any active orders right now',
            Icons.shopping_bag_outlined,
          );
        }
        
        return Padding(
          padding: const EdgeInsets.all(PremiumTheme.spacingL),
          child: AnimationLimiter(
            child: ListView.builder(
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return AnimationConfiguration.staggeredList(
                  position: index,
                  duration: PremiumTheme.mediumAnimation,
                  child: SlideAnimation(
                    verticalOffset: 50.0,
                    child: FadeInAnimation(
                      child: _buildOrderCard(order, isActive: true),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildPastOrders() {
    return Consumer2<OrderProvider, AuthProvider>(
      builder: (context, orderProvider, authProvider, child) {
        final user = authProvider.currentUser;
        if (user == null) {
          return _buildEmptyState(
            'Please Login First',
            'You need to be logged in to view your orders',
            Icons.person_off,
          );
        }

        final orders = orderProvider.getOrdersByUser(user.id)
            .where((order) => order.status == OrderStatus.completed ||
                             order.status == OrderStatus.cancelled)
            .toList();
        
        if (orders.isEmpty) {
          return _buildEmptyState(
            'No Past Orders',
            'Your order history will appear here',
            Icons.history,
          );
        }
        
        return Padding(
          padding: const EdgeInsets.all(PremiumTheme.spacingL),
          child: AnimationLimiter(
            child: ListView.builder(
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return AnimationConfiguration.staggeredList(
                  position: index,
                  duration: PremiumTheme.mediumAnimation,
                  child: SlideAnimation(
                    verticalOffset: 50.0,
                    child: FadeInAnimation(
                      child: _buildOrderCard(order, isActive: false),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildFavorites() {
    return _buildEmptyState(
      'No Favorites',
      'Orders you mark as favorite will appear here',
      Icons.favorite_outline,
    );
  }

  Widget _buildOrderCard(Order order, {required bool isActive}) {
    return PremiumOrderCard(
      orderId: order.id,
      vendorName: order.vendorName,
      totalAmount: order.totalAmount,
      status: _getStatusText(order.status),
      orderDate: order.createdAt,
      onTap: () => _showOrderDetails(order),
    );
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(PremiumTheme.spacingXXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: PremiumTheme.primaryBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Icon(
                icon,
                size: 50,
                color: PremiumTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: PremiumTheme.spacingL),
            Text(
              title,
              style: PremiumTheme.headlineSmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: PremiumTheme.spacingS),
            Text(
              subtitle,
              style: PremiumTheme.bodyMedium.copyWith(
                color: PremiumTheme.mediumGrey,
              ),
              textAlign: TextAlign.center,
            ),
            if (_selectedTabIndex == 0) ...[
              const SizedBox(height: PremiumTheme.spacingXL),
              PremiumButton(
                text: 'Browse Vendors',
                type: PremiumButtonType.primary,
                onPressed: () {
                  // Navigate to home screen
                },
                icon: Icons.restaurant,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getStatusText(OrderStatus status) {
    switch (status) {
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

  void _showOrderDetails(Order order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildOrderDetailsBottomSheet(order),
    );
  }

  Widget _buildOrderDetailsBottomSheet(Order order) {
    return Container(
      decoration: const BoxDecoration(
        color: PremiumTheme.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(PremiumTheme.radiusXLarge),
          topRight: Radius.circular(PremiumTheme.radiusXLarge),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: PremiumTheme.spacingL,
          right: PremiumTheme.spacingL,
          top: PremiumTheme.spacingL,
          bottom: MediaQuery.of(context).viewInsets.bottom + PremiumTheme.spacingL,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: PremiumTheme.mediumGrey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            
            const SizedBox(height: PremiumTheme.spacingL),
            
            Text(
              'Order Details',
              style: PremiumTheme.headlineSmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            
            const SizedBox(height: PremiumTheme.spacingM),
            
            // Order Info
            _buildOrderInfoRow('Order ID', '#${order.id}'),
            _buildOrderInfoRow('Vendor', order.vendorName),
            _buildOrderInfoRow('Total', '₹${order.totalAmount.toStringAsFixed(2)}'),
            _buildOrderInfoRow('Status', _getStatusText(order.status)),
            _buildOrderInfoRow('Date', _formatDate(order.createdAt)),
            
            const SizedBox(height: PremiumTheme.spacingL),
            
            // Actions
            Row(
              children: [
                Expanded(
                  child: PremiumButton(
                    text: 'Track Order',
                    type: PremiumButtonType.primary,
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (context, animation, secondaryAnimation) =>
                              const PremiumOrderTrackingScreen(),
                          transitionsBuilder: (context, animation, secondaryAnimation, child) {
                            return SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(1.0, 0.0),
                                end: Offset.zero,
                              ).animate(CurvedAnimation(
                                parent: animation,
                                curve: Curves.easeInOutCubic,
                              )),
                              child: child,
                            );
                          },
                          transitionDuration: const Duration(milliseconds: 500),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: PremiumTheme.spacingM),
                Expanded(
                  child: PremiumButton(
                    text: 'Reorder',
                    type: PremiumButtonType.outline,
                    onPressed: () {
                      Navigator.pop(context);
                      // Add to cart
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: PremiumTheme.spacingXS),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: PremiumTheme.bodyMedium.copyWith(
              color: PremiumTheme.mediumGrey,
            ),
          ),
          Text(
            value,
            style: PremiumTheme.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
