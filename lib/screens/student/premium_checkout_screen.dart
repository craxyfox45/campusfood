import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../theme/premium_theme.dart';
import '../../widgets/premium/premium_card.dart';
import '../../widgets/premium/premium_button.dart';
import '../../services/mock_data_service.dart';
import 'premium_order_tracking_screen.dart';

class PremiumCheckoutScreen extends StatefulWidget {
  const PremiumCheckoutScreen({super.key});

  @override
  State<PremiumCheckoutScreen> createState() => _PremiumCheckoutScreenState();
}

class _PremiumCheckoutScreenState extends State<PremiumCheckoutScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final _notesController = TextEditingController();
  final _promoController = TextEditingController();
  
  DateTime? _selectedPickupTime;
  String _selectedPaymentMethod = 'wallet';
  String? _selectedPromoCode;
  bool _isPlacingOrder = false;
  bool _isProcessingPayment = false;
  
  // Queue and wait time simulation
  int _estimatedWaitTime = 15;
  int _queuePosition = 3;
  bool _isQueueActive = true;

  List<Map<String, dynamic>> _getPaymentMethods(double walletBalance) {
    return [
      {
        'id': 'wallet',
        'name': 'Campus Wallet',
        'icon': Icons.account_balance_wallet,
        'description': 'Pay with your campus wallet balance',
        'balance': walletBalance,
        'isAvailable': true,
      },
      {
        'id': 'upi',
        'name': 'UPI Payment',
        'icon': Icons.payment,
        'description': 'Pay using UPI (Google Pay, PhonePe, etc.)',
        'balance': null,
        'isAvailable': true,
      },
      {
        'id': 'card',
        'name': 'Credit/Debit Card',
        'icon': Icons.credit_card,
        'description': 'Pay using your credit or debit card',
        'balance': null,
        'isAvailable': true,
      },
      {
        'id': 'cash',
        'name': 'Cash on Pickup',
        'icon': Icons.money,
        'description': 'Pay with cash when you pick up your order',
        'balance': null,
        'isAvailable': true,
      },
    ];
  }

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
    _simulateQueueUpdates();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _notesController.dispose();
    _promoController.dispose();
    super.dispose();
  }

  void _simulateQueueUpdates() {
    // Simulate queue position updates
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && _isQueueActive) {
        setState(() {
          _queuePosition = (_queuePosition - 1).clamp(1, 10);
          _estimatedWaitTime = (_estimatedWaitTime - 2).clamp(5, 30);
        });
        _simulateQueueUpdates();
      }
    });
  }

  Future<void> _placeOrder() async {
    if (_isPlacingOrder) return;
    
    setState(() {
      _isPlacingOrder = true;
      _isProcessingPayment = true;
    });

    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    // Simulate payment processing
    await Future.delayed(const Duration(seconds: 2));

    // Get vendor info
    final vendorId = cartProvider.selectedVendorId!;
    final vendor = MockDataService.getVendorById(vendorId);
    final vendorName = vendor?.name ?? 'Unknown Vendor';
    
    // Prepare order items
    final orderItems = cartProvider.items.map((cartItem) => {
      'menuItemId': cartItem.menuItem.id,
      'name': cartItem.menuItem.name,
      'price': cartItem.menuItem.discountedPrice,
      'quantity': cartItem.quantity,
      'specialInstructions': cartItem.specialInstructions,
    }).toList();

    // Calculate final total with tax
    final finalTotal = cartProvider.total * 1.05;

    if (authProvider.currentUser == null) {
      setState(() {
        _isPlacingOrder = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User not found. Please login again.'),
          backgroundColor: PremiumTheme.errorRed,
        ),
      );
      return;
    }

    final success = await orderProvider.placeOrder(
      userId: authProvider.currentUser!.id,
      vendorId: vendorId,
      vendorName: vendorName,
      items: orderItems,
      subtotal: cartProvider.subtotal,
      discountAmount: cartProvider.totalDiscount,
      deliveryFee: 0.0,
      totalAmount: finalTotal,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      scheduledPickupTime: _selectedPickupTime,
      paymentMethod: _selectedPaymentMethod,
    );

    setState(() {
      _isProcessingPayment = false;
    });

    if (success && mounted) {
      // Clear cart
      cartProvider.clearCart();
      
      // Navigate to order tracking
      Navigator.pushAndRemoveUntil(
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
        (route) => route.isFirst,
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Order placed successfully!'),
          backgroundColor: PremiumTheme.successGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
          ),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to place order. Please try again.'),
          backgroundColor: PremiumTheme.errorRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
          ),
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
      backgroundColor: PremiumTheme.lightGrey,
      body: Consumer2<CartProvider, AuthProvider>(
        builder: (context, cartProvider, authProvider, child) {
          if (cartProvider.isEmpty) {
            return const Center(
              child: Text('Cart is empty'),
            );
          }

          return FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: CustomScrollView(
                slivers: [
                  // Premium App Bar
                  _buildSliverAppBar(),
                  
                  // Checkout Content
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        // Queue Status Card
                        _buildQueueStatusCard(),
                        
                        const SizedBox(height: PremiumTheme.spacingL),
                        
                        // Order Summary
                        _buildOrderSummary(cartProvider),
                        
                        const SizedBox(height: PremiumTheme.spacingL),
                        
                        // Pickup Time Selection
                        _buildPickupTimeCard(),
                        
                        const SizedBox(height: PremiumTheme.spacingL),
                        
                        // Payment Methods
                        _buildPaymentMethodsCard(authProvider),
                        
                        const SizedBox(height: PremiumTheme.spacingL),
                        
                        // Promo Code
                        _buildPromoCodeCard(),
                        
                        const SizedBox(height: PremiumTheme.spacingL),
                        
                        // Special Instructions
                        _buildSpecialInstructionsCard(),
                        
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
      // Sticky Bottom Bar
      bottomNavigationBar: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          if (cartProvider.isEmpty) return const SizedBox.shrink();
          
          final finalTotal = cartProvider.total * 1.05;
          
          return Container(
            padding: const EdgeInsets.all(PremiumTheme.spacingL),
            decoration: BoxDecoration(
              color: PremiumTheme.white,
              boxShadow: [
                BoxShadow(
                  color: PremiumTheme.mediumGrey.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Total Amount
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Amount',
                        style: PremiumTheme.titleLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '₹${finalTotal.toStringAsFixed(2)}',
                        style: PremiumTheme.headlineSmall.copyWith(
                          color: PremiumTheme.primaryBlue,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: PremiumTheme.spacingM),
                  
                  // Place Order Button
                  PremiumButton(
                    text: _isPlacingOrder ? 'Processing...' : 'Place Order',
                    type: PremiumButtonType.gradient,
                    onPressed: _isPlacingOrder ? null : _placeOrder,
                    isFullWidth: true,
                    icon: _isPlacingOrder ? null : Icons.shopping_bag,
                    isLoading: _isPlacingOrder,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSliverAppBar() {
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
        'Checkout',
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
                    Icons.shopping_bag,
                    color: PremiumTheme.white,
                    size: 24,
                  ),
                  const SizedBox(width: PremiumTheme.spacingS),
                  Text(
                    'Complete your order',
                    style: PremiumTheme.titleMedium.copyWith(
                      color: PremiumTheme.white,
                      fontWeight: FontWeight.w600,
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

  Widget _buildQueueStatusCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.queue,
                  color: PremiumTheme.primaryBlue,
                  size: 24,
                ),
                const SizedBox(width: PremiumTheme.spacingS),
                Text(
                  'Queue Status',
                  style: PremiumTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: PremiumTheme.spacingM),
            
            Row(
              children: [
                // Queue Position
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(PremiumTheme.spacingM),
                    decoration: BoxDecoration(
                      color: PremiumTheme.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '$_queuePosition',
                          style: PremiumTheme.headlineMedium.copyWith(
                            color: PremiumTheme.primaryBlue,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Position in Queue',
                          style: PremiumTheme.bodySmall.copyWith(
                            color: PremiumTheme.primaryBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(width: PremiumTheme.spacingM),
                
                // Wait Time
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(PremiumTheme.spacingM),
                    decoration: BoxDecoration(
                      color: PremiumTheme.warningOrange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '$_estimatedWaitTime min',
                          style: PremiumTheme.headlineMedium.copyWith(
                            color: PremiumTheme.warningOrange,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Estimated Wait',
                          style: PremiumTheme.bodySmall.copyWith(
                            color: PremiumTheme.warningOrange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: PremiumTheme.spacingM),
            
            // Progress Bar
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: PremiumTheme.lightGrey,
                borderRadius: BorderRadius.circular(4),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: (10 - _queuePosition) / 10,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [PremiumTheme.primaryBlue, PremiumTheme.successGreen],
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary(CartProvider cartProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Summary',
              style: PremiumTheme.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: PremiumTheme.spacingM),
            
            // Items
            ...cartProvider.items.map((cartItem) => Padding(
              padding: const EdgeInsets.only(bottom: PremiumTheme.spacingS),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${cartItem.quantity}x ${cartItem.menuItem.name}',
                      style: PremiumTheme.bodyMedium,
                    ),
                  ),
                  Text(
                    '₹${cartItem.totalPrice.toStringAsFixed(2)}',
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
            
            // Totals
            _buildSummaryRow('Subtotal', '₹${cartProvider.subtotal.toStringAsFixed(2)}'),
            
            if (cartProvider.totalDiscount > 0) ...[
              const SizedBox(height: PremiumTheme.spacingS),
              _buildSummaryRow(
                'Discount',
                '-₹${cartProvider.totalDiscount.toStringAsFixed(2)}',
                isDiscount: true,
              ),
            ],
            
            const SizedBox(height: PremiumTheme.spacingS),
            _buildSummaryRow('Delivery Fee', '₹0.00'),
            
            const SizedBox(height: PremiumTheme.spacingS),
            _buildSummaryRow('Tax (5%)', '₹${(cartProvider.total * 0.05).toStringAsFixed(2)}'),
            
            const SizedBox(height: PremiumTheme.spacingM),
            const Divider(),
            const SizedBox(height: PremiumTheme.spacingM),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: PremiumTheme.titleLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '₹${(cartProvider.total * 1.05).toStringAsFixed(2)}',
                  style: PremiumTheme.titleLarge.copyWith(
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

  Widget _buildPickupTimeCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pickup Time',
              style: PremiumTheme.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: PremiumTheme.spacingM),
            
            // Quick time options
            Wrap(
              spacing: PremiumTheme.spacingS,
              runSpacing: PremiumTheme.spacingS,
              children: [
                _buildTimeOption(
                  'ASAP',
                  null,
                  _selectedPickupTime == null,
                ),
                _buildTimeOption(
                  '30 min',
                  DateTime.now().add(const Duration(minutes: 30)),
                  _selectedPickupTime != null && 
                      _selectedPickupTime!.difference(DateTime.now()).inMinutes <= 35,
                ),
                _buildTimeOption(
                  '1 hour',
                  DateTime.now().add(const Duration(hours: 1)),
                  _selectedPickupTime != null && 
                      _selectedPickupTime!.difference(DateTime.now()).inHours <= 1,
                ),
              ],
            ),
            
            const SizedBox(height: PremiumTheme.spacingM),
            
            // Custom time picker
            PremiumButton(
              text: _selectedPickupTime == null 
                  ? 'Select custom time'
                  : DateFormat('MMM dd, h:mm a').format(_selectedPickupTime!),
              type: PremiumButtonType.outline,
              onPressed: _selectCustomTime,
              icon: Icons.schedule,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeOption(String label, DateTime? time, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPickupTime = time;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: PremiumTheme.spacingM,
          vertical: PremiumTheme.spacingS,
        ),
        decoration: BoxDecoration(
          color: isSelected ? PremiumTheme.primaryBlue : PremiumTheme.lightGrey,
          borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
          border: Border.all(
            color: isSelected ? PremiumTheme.primaryBlue : PremiumTheme.mediumGrey,
          ),
        ),
        child: Text(
          label,
          style: PremiumTheme.bodyMedium.copyWith(
            color: isSelected ? PremiumTheme.white : PremiumTheme.darkGrey,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodsCard(AuthProvider authProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment Method',
              style: PremiumTheme.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: PremiumTheme.spacingM),
            
            ..._getPaymentMethods(authProvider.currentUser?.walletBalance ?? 0.0).map((method) => _buildPaymentMethodOption(method)),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodOption(Map<String, dynamic> method) {
    final isSelected = _selectedPaymentMethod == method['id'];
    final isAvailable = method['isAvailable'] as bool;
    
    return GestureDetector(
      onTap: isAvailable ? () {
        setState(() {
          _selectedPaymentMethod = method['id'];
        });
      } : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: PremiumTheme.spacingS),
        padding: const EdgeInsets.all(PremiumTheme.spacingM),
        decoration: BoxDecoration(
          color: isSelected 
              ? PremiumTheme.primaryBlue.withOpacity(0.1)
              : PremiumTheme.white,
          borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
          border: Border.all(
            color: isSelected 
                ? PremiumTheme.primaryBlue
                : PremiumTheme.lightGrey,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              method['icon'],
              color: isSelected ? PremiumTheme.primaryBlue : PremiumTheme.mediumGrey,
              size: 24,
            ),
            const SizedBox(width: PremiumTheme.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method['name'],
                    style: PremiumTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isSelected ? PremiumTheme.primaryBlue : PremiumTheme.darkGrey,
                    ),
                  ),
                  Text(
                    method['description'],
                    style: PremiumTheme.bodySmall.copyWith(
                      color: PremiumTheme.mediumGrey,
                    ),
                  ),
                  if (method['balance'] != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Balance: ₹${method['balance'].toStringAsFixed(2)}',
                      style: PremiumTheme.bodySmall.copyWith(
                        color: PremiumTheme.successGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: PremiumTheme.primaryBlue,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoCodeCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Promo Code',
              style: PremiumTheme.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: PremiumTheme.spacingM),
            
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _promoController,
                    decoration: InputDecoration(
                      hintText: 'Enter promo code',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: PremiumTheme.spacingM,
                        vertical: PremiumTheme.spacingS,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: PremiumTheme.spacingM),
                PremiumButton(
                  text: 'Apply',
                  type: PremiumButtonType.outline,
                  onPressed: _applyPromoCode,
                ),
              ],
            ),
            
            if (_selectedPromoCode != null) ...[
              const SizedBox(height: PremiumTheme.spacingM),
              Container(
                padding: const EdgeInsets.all(PremiumTheme.spacingM),
                decoration: BoxDecoration(
                  color: PremiumTheme.successGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: PremiumTheme.successGreen,
                      size: 20,
                    ),
                    const SizedBox(width: PremiumTheme.spacingS),
                    Text(
                      'Promo code "$_selectedPromoCode" applied!',
                      style: PremiumTheme.bodyMedium.copyWith(
                        color: PremiumTheme.successGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSpecialInstructionsCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Special Instructions',
              style: PremiumTheme.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: PremiumTheme.spacingM),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Any special requests or notes for your order...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                ),
                contentPadding: const EdgeInsets.all(PremiumTheme.spacingM),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isDiscount = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: PremiumTheme.bodyMedium.copyWith(
            color: isDiscount ? PremiumTheme.successGreen : PremiumTheme.mediumGrey,
          ),
        ),
        Text(
          value,
          style: PremiumTheme.bodyMedium.copyWith(
            color: isDiscount ? PremiumTheme.successGreen : PremiumTheme.darkGrey,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Future<void> _selectCustomTime() async {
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
        setState(() {
          _selectedPickupTime = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  void _applyPromoCode() {
    final code = _promoController.text.trim();
    if (code.isNotEmpty) {
      setState(() {
        _selectedPromoCode = code;
      });
      _promoController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Promo code "$code" applied successfully!'),
          backgroundColor: PremiumTheme.successGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
          ),
        ),
      );
    }
  }
}
