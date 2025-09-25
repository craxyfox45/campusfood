import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../constants/app_theme.dart';
import '../../constants/app_constants.dart';
import '../../models/order.dart';
import 'vendor_offer_management_screen.dart';
import 'vendor_brand_management_screen.dart';

class VendorDashboardScreen extends StatefulWidget {
  const VendorDashboardScreen({super.key});

  @override
  State<VendorDashboardScreen> createState() => _VendorDashboardScreenState();
}

class _VendorDashboardScreenState extends State<VendorDashboardScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  int _selectedIndex = 0;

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
    
    // Initialize order provider with mock data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrderProvider>(context, listen: false).initialize();
    });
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
        title: const Text('Vendor Dashboard'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.white,
        elevation: 0,
      ),
      drawer: _buildDrawer(),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: IndexedStack(
            index: _selectedIndex,
            children: const [
              _DashboardOverview(),
              _OrdersManagement(),
              _MenuManagement(),
              _SalesReport(),
              _OffersManagement(),
              _BrandManagement(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: AppTheme.primaryBlue,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: AppTheme.white,
                  child: Icon(
                    Icons.restaurant,
                    size: 30,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Campus Cafe',
                  style: TextStyle(
                    color: AppTheme.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Vendor Dashboard',
                  style: TextStyle(
                    color: AppTheme.white,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          _DrawerItem(
            icon: Icons.dashboard,
            title: 'Overview',
            isSelected: _selectedIndex == 0,
            onTap: () {
              setState(() {
                _selectedIndex = 0;
              });
              Navigator.pop(context);
            },
          ),
          _DrawerItem(
            icon: Icons.receipt_long,
            title: 'Orders',
            isSelected: _selectedIndex == 1,
            onTap: () {
              setState(() {
                _selectedIndex = 1;
              });
              Navigator.pop(context);
            },
          ),
          _DrawerItem(
            icon: Icons.restaurant_menu,
            title: 'Menu',
            isSelected: _selectedIndex == 2,
            onTap: () {
              setState(() {
                _selectedIndex = 2;
              });
              Navigator.pop(context);
            },
          ),
          _DrawerItem(
            icon: Icons.analytics,
            title: 'Sales Report',
            isSelected: _selectedIndex == 3,
            onTap: () {
              setState(() {
                _selectedIndex = 3;
              });
              Navigator.pop(context);
            },
          ),
          _DrawerItem(
            icon: Icons.local_offer,
            title: 'Offers & Discounts',
            isSelected: _selectedIndex == 4,
            onTap: () {
              setState(() {
                _selectedIndex = 4;
              });
              Navigator.pop(context);
            },
          ),
          _DrawerItem(
            icon: Icons.palette,
            title: 'Brand Management',
            isSelected: _selectedIndex == 5,
            onTap: () {
              setState(() {
                _selectedIndex = 5;
              });
              Navigator.pop(context);
            },
          ),
          const Divider(),
          _DrawerItem(
            icon: Icons.settings,
            title: 'Settings',
            onTap: () {
              Navigator.pop(context);
            },
          ),
          _DrawerItem(
            icon: Icons.logout,
            title: 'Logout',
            onTap: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.title,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? AppTheme.primaryBlue : AppTheme.mediumGrey,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? AppTheme.primaryBlue : AppTheme.darkGrey,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onTap: onTap,
    );
  }
}

class _DashboardOverview extends StatelessWidget {
  const _DashboardOverview();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stats Cards
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Today\'s Orders',
                  value: '12',
                  icon: Icons.receipt_long,
                  color: AppTheme.primaryBlue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _StatCard(
                  title: 'Revenue',
                  value: '\$245.50',
                  icon: Icons.attach_money,
                  color: AppTheme.successGreen,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Pending Orders',
                  value: '3',
                  icon: Icons.pending,
                  color: AppTheme.warningOrange,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _StatCard(
                  title: 'Rating',
                  value: '4.5',
                  icon: Icons.star,
                  color: AppTheme.warningOrange,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Recent Orders
          Text(
            'Recent Orders',
            style: AppTheme.headingSmall,
          ),
          const SizedBox(height: 16),
          
          Consumer<OrderProvider>(
            builder: (context, orderProvider, child) {
              final recentOrders = orderProvider.orders.take(5).toList();
              
              if (recentOrders.isEmpty) {
                return const Center(
                  child: Text('No recent orders'),
                );
              }
              
              return Column(
                children: recentOrders.map((order) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getStatusColor(order.status).withOpacity(0.1),
                      child: Icon(
                        _getStatusIcon(order.status),
                        color: _getStatusColor(order.status),
                      ),
                    ),
                    title: Text('Order #${order.id}'),
                    subtitle: Text('${order.items.length} items • \$${order.totalAmount.toStringAsFixed(2)}'),
                    trailing: Text(
                      _getStatusLabel(order.status),
                      style: TextStyle(
                        color: _getStatusColor(order.status),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.trending_up,
                    color: color,
                    size: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: AppTheme.headingSmall.copyWith(
                color: AppTheme.darkGrey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.mediumGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrdersManagement extends StatelessWidget {
  const _OrdersManagement();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Orders Management - Coming Soon'),
    );
  }
}

class _MenuManagement extends StatelessWidget {
  const _MenuManagement();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Menu Management - Coming Soon'),
    );
  }
}

class _SalesReport extends StatelessWidget {
  const _SalesReport();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Sales Report - Coming Soon'),
    );
  }
}

class _OffersManagement extends StatelessWidget {
  const _OffersManagement();

  @override
  Widget build(BuildContext context) {
    return const VendorOfferManagementScreen();
  }
}

class _BrandManagement extends StatelessWidget {
  const _BrandManagement();

  @override
  Widget build(BuildContext context) {
    return const VendorBrandManagementScreen();
  }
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

IconData _getStatusIcon(OrderStatus status) {
  switch (status) {
    case OrderStatus.placed:
      return Icons.shopping_cart;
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

String _getStatusLabel(OrderStatus status) {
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
