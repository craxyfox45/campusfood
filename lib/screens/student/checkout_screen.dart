import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../constants/app_theme.dart';
import '../../constants/app_constants.dart';
import '../../widgets/custom_button.dart';
import 'order_tracking_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  final _notesController = TextEditingController();
  DateTime? _selectedPickupTime;
  bool _isPlacingOrder = false;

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
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (_isPlacingOrder) return;
    
    setState(() {
      _isPlacingOrder = true;
    });

    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    // Get vendor info (assuming all items are from same vendor)
    final vendorId = cartProvider.selectedVendorId!;
    final vendorName = 'Vendor Name'; // This should come from vendor data
    
    // Prepare order items
    final orderItems = cartProvider.items.map((cartItem) => {
      'menuItemId': cartItem.menuItem.id,
      'name': cartItem.menuItem.name,
      'price': cartItem.menuItem.discountedPrice,
      'quantity': cartItem.quantity,
      'specialInstructions': cartItem.specialInstructions,
    }).toList();

    final success = await orderProvider.placeOrder(
      userId: authProvider.currentUser!.id,
      vendorId: vendorId,
      vendorName: vendorName,
      items: orderItems,
      subtotal: cartProvider.subtotal,
      discountAmount: cartProvider.totalDiscount,
      deliveryFee: 0.0,
      totalAmount: cartProvider.total,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      scheduledPickupTime: _selectedPickupTime,
    );

    if (success && mounted) {
      // Clear cart
      cartProvider.clearCart();
      
      // Navigate to order tracking
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const OrderTrackingScreen(),
        ),
        (route) => route.isFirst,
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order placed successfully!'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to place order. Please try again.'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    }

    setState(() {
      _isPlacingOrder = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.white,
        elevation: 0,
      ),
      body: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          if (cartProvider.isEmpty) {
            return const Center(
              child: Text('Cart is empty'),
            );
          }

          return FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppConstants.defaultPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Order Summary
                          _OrderSummaryCard(cartProvider: cartProvider),
                          
                          const SizedBox(height: 24),
                          
                          // Pickup Time Selection
                          _PickupTimeCard(
                            selectedTime: _selectedPickupTime,
                            onTimeSelected: (time) {
                              setState(() {
                                _selectedPickupTime = time;
                              });
                            },
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // Special Instructions
                          _SpecialInstructionsCard(
                            controller: _notesController,
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // Payment Method
                          _PaymentMethodCard(),
                        ],
                      ),
                    ),
                  ),
                  
                  // Checkout Button
                  Container(
                    padding: const EdgeInsets.all(AppConstants.defaultPadding),
                    decoration: const BoxDecoration(
                      color: AppTheme.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, -2),
                        ),
                      ],
                    ),
                    child: CustomButton(
                      text: 'Place Order',
                      onPressed: _isPlacingOrder ? null : _placeOrder,
                      width: double.infinity,
                      icon: Icons.shopping_bag,
                      isLoading: _isPlacingOrder,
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
}

class _OrderSummaryCard extends StatelessWidget {
  final CartProvider cartProvider;

  const _OrderSummaryCard({required this.cartProvider});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Summary',
              style: AppTheme.headingSmall,
            ),
            const SizedBox(height: 16),
            
            // Items
            ...cartProvider.items.map((cartItem) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${cartItem.quantity}x ${cartItem.menuItem.name}',
                      style: AppTheme.bodyMedium,
                    ),
                  ),
                  Text(
                    NumberFormat.currency(symbol: '\$').format(cartItem.totalPrice),
                    style: AppTheme.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )),
            
            const Divider(),
            
            // Totals
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Subtotal',
                  style: AppTheme.bodyMedium,
                ),
                Text(
                  NumberFormat.currency(symbol: '\$').format(cartProvider.subtotal),
                  style: AppTheme.bodyMedium,
                ),
              ],
            ),
            
            if (cartProvider.totalDiscount > 0) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Discount',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.successGreen,
                    ),
                  ),
                  Text(
                    '-${NumberFormat.currency(symbol: '\$').format(cartProvider.totalDiscount)}',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.successGreen,
                    ),
                  ),
                ],
              ),
            ],
            
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Delivery Fee',
                  style: AppTheme.bodyMedium,
                ),
                Text(
                  NumberFormat.currency(symbol: '\$').format(0.0),
                  style: AppTheme.bodyMedium,
                ),
              ],
            ),
            
            const Divider(),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: AppTheme.headingSmall,
                ),
                Text(
                  NumberFormat.currency(symbol: '\$').format(cartProvider.total),
                  style: AppTheme.headingSmall.copyWith(
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PickupTimeCard extends StatelessWidget {
  final DateTime? selectedTime;
  final Function(DateTime) onTimeSelected;

  const _PickupTimeCard({
    required this.selectedTime,
    required this.onTimeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pickup Time',
              style: AppTheme.headingSmall,
            ),
            const SizedBox(height: 16),
            
            // Quick time options
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _TimeOption(
                  label: 'ASAP',
                  time: null,
                  isSelected: selectedTime == null,
                  onTap: () => onTimeSelected(DateTime.now()),
                ),
                _TimeOption(
                  label: '30 min',
                  time: DateTime.now().add(const Duration(minutes: 30)),
                  isSelected: selectedTime != null && 
                      selectedTime!.difference(DateTime.now()).inMinutes <= 35,
                  onTap: () => onTimeSelected(DateTime.now().add(const Duration(minutes: 30))),
                ),
                _TimeOption(
                  label: '1 hour',
                  time: DateTime.now().add(const Duration(hours: 1)),
                  isSelected: selectedTime != null && 
                      selectedTime!.difference(DateTime.now()).inHours <= 1,
                  onTap: () => onTimeSelected(DateTime.now().add(const Duration(hours: 1))),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Custom time picker
            OutlinedButton.icon(
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 7)),
                );
                
                if (date != null) {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  
                  if (time != null) {
                    final selectedDateTime = DateTime(
                      date.year,
                      date.month,
                      date.day,
                      time.hour,
                      time.minute,
                    );
                    onTimeSelected(selectedDateTime);
                  }
                }
              },
              icon: const Icon(Icons.schedule),
              label: Text(
                selectedTime == null 
                    ? 'Select custom time'
                    : DateFormat('MMM dd, h:mm a').format(selectedTime!),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeOption extends StatelessWidget {
  final String label;
  final DateTime? time;
  final bool isSelected;
  final VoidCallback onTap;

  const _TimeOption({
    required this.label,
    required this.time,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBlue : AppTheme.lightGrey,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primaryBlue : AppTheme.mediumGrey,
          ),
        ),
        child: Text(
          label,
          style: AppTheme.bodySmall.copyWith(
            color: isSelected ? AppTheme.white : AppTheme.darkGrey,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _SpecialInstructionsCard extends StatelessWidget {
  final TextEditingController controller;

  const _SpecialInstructionsCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Special Instructions',
              style: AppTheme.headingSmall,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Any special requests or notes for your order...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment Method',
              style: AppTheme.headingSmall,
            ),
            const SizedBox(height: 16),
            
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.primaryBlue.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.account_balance_wallet,
                    color: AppTheme.primaryBlue,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Campus Wallet',
                          style: AppTheme.bodyLarge.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Pay with your campus wallet balance',
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.mediumGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.check_circle,
                    color: AppTheme.primaryBlue,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
