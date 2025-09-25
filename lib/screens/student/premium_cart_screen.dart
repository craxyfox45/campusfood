import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/cart_provider.dart';
import '../../theme/premium_theme.dart';
import '../../widgets/premium/premium_card.dart';
import '../../widgets/premium/premium_button.dart';
import '../../models/cart_item.dart';
import '../../services/mock_data_service.dart';
import 'premium_checkout_screen.dart';

class PremiumCartScreen extends StatefulWidget {
  const PremiumCartScreen({super.key});

  @override
  State<PremiumCartScreen> createState() => _PremiumCartScreenState();
}

class _PremiumCartScreenState extends State<PremiumCartScreen>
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
      body: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          if (cartProvider.isEmpty) {
            return _buildEmptyCart();
          }

          return FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: CustomScrollView(
                slivers: [
                  // Premium App Bar
                  _buildSliverAppBar(cartProvider),
                  
                  // Cart Content
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        // Vendor Info Card
                        _buildVendorInfoCard(cartProvider),
                        
                        const SizedBox(height: PremiumTheme.spacingL),
                        
                        // Cart Items
                        _buildCartItems(cartProvider),
                        
                        const SizedBox(height: PremiumTheme.spacingL),
                        
                        // Order Summary
                        _buildOrderSummary(cartProvider),
                        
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
                        '₹${cartProvider.total.toStringAsFixed(2)}',
                        style: PremiumTheme.headlineSmall.copyWith(
                          color: PremiumTheme.primaryBlue,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: PremiumTheme.spacingM),
                  
                  // Checkout Button
                  PremiumButton(
                    text: 'Proceed to Checkout',
                    type: PremiumButtonType.gradient,
                    onPressed: () {
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (context, animation, secondaryAnimation) =>
                              const PremiumCheckoutScreen(),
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
                    isFullWidth: true,
                    icon: Icons.shopping_bag,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyCart() {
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
                    Icons.shopping_cart_outlined,
                    size: 60,
                    color: PremiumTheme.mediumGrey,
                  ),
                ).animate().scale(
                  delay: const Duration(milliseconds: 200),
                  duration: PremiumTheme.mediumAnimation,
                ),
                
                const SizedBox(height: PremiumTheme.spacingXL),
                
                Text(
                  'Your cart is empty',
                  style: PremiumTheme.headlineMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: PremiumTheme.darkGrey,
                  ),
                ).animate().fadeIn(
                  delay: const Duration(milliseconds: 400),
                ),
                
                const SizedBox(height: PremiumTheme.spacingM),
                
                Text(
                  'Add some delicious items to get started!',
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
                    Navigator.pop(context);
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

  Widget _buildSliverAppBar(CartProvider cartProvider) {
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
        'Shopping Cart',
        style: PremiumTheme.titleLarge.copyWith(
          color: PremiumTheme.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.delete_outline, color: PremiumTheme.white),
          onPressed: () => _showClearCartDialog(cartProvider),
        ),
      ],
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
                    Icons.shopping_cart,
                    color: PremiumTheme.white,
                    size: 24,
                  ),
                  const SizedBox(width: PremiumTheme.spacingS),
                  Text(
                    '${cartProvider.itemCount} items',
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
                      '₹${cartProvider.total.toStringAsFixed(2)}',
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

  Widget _buildVendorInfoCard(CartProvider cartProvider) {
    if (cartProvider.selectedVendorId == null) return const SizedBox.shrink();
    
    final vendor = MockDataService.getVendorById(cartProvider.selectedVendorId!);
    if (vendor == null) return const SizedBox.shrink();
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        child: Row(
          children: [
            // Vendor Image
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                child: CachedNetworkImage(
                  imageUrl: vendor.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: PremiumTheme.lightGrey,
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: PremiumTheme.primaryBlue,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: PremiumTheme.lightGrey,
                    child: const Icon(
                      Icons.restaurant,
                      color: PremiumTheme.mediumGrey,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
            
            const SizedBox(width: PremiumTheme.spacingM),
            
            // Vendor Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vendor.name,
                    style: PremiumTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    vendor.description,
                    style: PremiumTheme.bodyMedium.copyWith(
                      color: PremiumTheme.mediumGrey,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        color: PremiumTheme.warningOrange,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        vendor.rating.toString(),
                        style: PremiumTheme.bodySmall.copyWith(
                          color: PremiumTheme.warningOrange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '• ${vendor.estimatedPrepTime} min',
                        style: PremiumTheme.bodySmall.copyWith(
                          color: PremiumTheme.mediumGrey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Status Indicator
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: PremiumTheme.spacingS,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: vendor.isOpen 
                    ? PremiumTheme.successGreen.withOpacity(0.1)
                    : PremiumTheme.errorRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(PremiumTheme.radiusSmall),
              ),
              child: Text(
                vendor.isOpen ? 'Open' : 'Closed',
                style: PremiumTheme.labelSmall.copyWith(
                  color: vendor.isOpen 
                      ? PremiumTheme.successGreen
                      : PremiumTheme.errorRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItems(CartProvider cartProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Items',
            style: PremiumTheme.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: PremiumTheme.spacingM),
          
          AnimationLimiter(
            child: Column(
              children: List.generate(cartProvider.items.length, (index) {
                final cartItem = cartProvider.items[index];
                return AnimationConfiguration.staggeredList(
                  position: index,
                  duration: PremiumTheme.mediumAnimation,
                  child: SlideAnimation(
                    verticalOffset: 50.0,
                    child: FadeInAnimation(
                      child: _buildCartItemCard(cartItem, cartProvider),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItemCard(CartItem cartItem, CartProvider cartProvider) {
    return PremiumCard(
      margin: const EdgeInsets.only(bottom: PremiumTheme.spacingM),
      child: Row(
        children: [
          // Item Image
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
              child: CachedNetworkImage(
                imageUrl: cartItem.menuItem.imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: PremiumTheme.lightGrey,
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: PremiumTheme.primaryBlue,
                      strokeWidth: 2,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: PremiumTheme.lightGrey,
                  child: const Icon(
                    Icons.fastfood,
                    color: PremiumTheme.mediumGrey,
                    size: 32,
                  ),
                ),
              ),
            ),
          ),
          
          const SizedBox(width: PremiumTheme.spacingM),
          
          // Item Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cartItem.menuItem.name,
                  style: PremiumTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  cartItem.menuItem.description,
                  style: PremiumTheme.bodySmall.copyWith(
                    color: PremiumTheme.mediumGrey,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                
                // Price and Discount
                Row(
                  children: [
                    Text(
                      '₹${cartItem.menuItem.discountedPrice.toStringAsFixed(2)}',
                      style: PremiumTheme.titleMedium.copyWith(
                        color: PremiumTheme.primaryBlue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (cartItem.menuItem.discountPercentage > 0) ...[
                      const SizedBox(width: PremiumTheme.spacingS),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: PremiumTheme.spacingS,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: PremiumTheme.successGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(PremiumTheme.radiusSmall),
                        ),
                        child: Text(
                          '${cartItem.menuItem.discountPercentage.toStringAsFixed(0)}% OFF',
                          style: PremiumTheme.labelSmall.copyWith(
                            color: PremiumTheme.successGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                
                if (cartItem.specialInstructions != null && 
                    cartItem.specialInstructions!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Note: ${cartItem.specialInstructions}',
                    style: PremiumTheme.bodySmall.copyWith(
                      color: PremiumTheme.mediumGrey,
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          
          // Quantity Controls
          Column(
            children: [
              // Quantity Selector
              Container(
                decoration: BoxDecoration(
                  color: PremiumTheme.lightGrey,
                  borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Decrease Button
                    GestureDetector(
                      onTap: cartItem.quantity > 1 
                          ? () => cartProvider.updateQuantity(
                                cartItem.menuItem.id,
                                cartItem.quantity - 1,
                                specialInstructions: cartItem.specialInstructions,
                              )
                          : null,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: cartItem.quantity > 1 
                              ? PremiumTheme.primaryBlue
                              : PremiumTheme.mediumGrey.withOpacity(0.3),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(PremiumTheme.radiusMedium),
                            bottomLeft: Radius.circular(PremiumTheme.radiusMedium),
                          ),
                        ),
                        child: Icon(
                          Icons.remove,
                          color: cartItem.quantity > 1 
                              ? PremiumTheme.white
                              : PremiumTheme.mediumGrey,
                          size: 18,
                        ),
                      ),
                    ),
                    
                    // Quantity Display
                    Container(
                      width: 40,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: PremiumTheme.white,
                      ),
                      child: Center(
                        child: Text(
                          '${cartItem.quantity}',
                          style: PremiumTheme.titleSmall.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    
                    // Increase Button
                    GestureDetector(
                      onTap: () => cartProvider.updateQuantity(
                        cartItem.menuItem.id,
                        cartItem.quantity + 1,
                        specialInstructions: cartItem.specialInstructions,
                      ),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: PremiumTheme.primaryBlue,
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(PremiumTheme.radiusMedium),
                            bottomRight: Radius.circular(PremiumTheme.radiusMedium),
                          ),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: PremiumTheme.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: PremiumTheme.spacingS),
              
              // Remove Button
              GestureDetector(
                onTap: () => cartProvider.removeItem(
                  cartItem.menuItem.id,
                  specialInstructions: cartItem.specialInstructions,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: PremiumTheme.spacingS,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: PremiumTheme.errorRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(PremiumTheme.radiusSmall),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.delete_outline,
                        color: PremiumTheme.errorRed,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Remove',
                        style: PremiumTheme.labelSmall.copyWith(
                          color: PremiumTheme.errorRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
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
            
            // Subtotal
            _buildSummaryRow(
              'Subtotal',
              '₹${cartProvider.subtotal.toStringAsFixed(2)}',
            ),
            
            // Discount
            if (cartProvider.totalDiscount > 0) ...[
              const SizedBox(height: PremiumTheme.spacingS),
              _buildSummaryRow(
                'Discount',
                '-₹${cartProvider.totalDiscount.toStringAsFixed(2)}',
                isDiscount: true,
              ),
            ],
            
            // Delivery Fee
            const SizedBox(height: PremiumTheme.spacingS),
            _buildSummaryRow(
              'Delivery Fee',
              '₹0.00',
            ),
            
            // Tax
            const SizedBox(height: PremiumTheme.spacingS),
            _buildSummaryRow(
              'Tax (5%)',
              '₹${(cartProvider.total * 0.05).toStringAsFixed(2)}',
            ),
            
            const SizedBox(height: PremiumTheme.spacingM),
            const Divider(),
            const SizedBox(height: PremiumTheme.spacingM),
            
            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Amount',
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

  void _showClearCartDialog(CartProvider cartProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumTheme.radiusLarge),
        ),
        title: Text(
          'Clear Cart',
          style: PremiumTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Are you sure you want to remove all items from your cart?',
          style: PremiumTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: PremiumTheme.bodyMedium.copyWith(
                color: PremiumTheme.mediumGrey,
              ),
            ),
          ),
          PremiumButton(
            text: 'Clear',
            type: PremiumButtonType.outline,
            onPressed: () {
              cartProvider.clearCart();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Cart cleared successfully'),
                  backgroundColor: PremiumTheme.successGreen,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
