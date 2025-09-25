import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../theme/premium_theme.dart';
import '../../widgets/premium/premium_card.dart';
import '../../widgets/premium/premium_button.dart';
import '../../models/vendor.dart';
import '../../models/menu_item.dart';
import '../../services/mock_data_service.dart';

class PremiumVendorMenuScreenV2 extends StatefulWidget {
  final Vendor vendor;

  const PremiumVendorMenuScreenV2({
    super.key,
    required this.vendor,
  });

  @override
  State<PremiumVendorMenuScreenV2> createState() => _PremiumVendorMenuScreenV2State();
}

class _PremiumVendorMenuScreenV2State extends State<PremiumVendorMenuScreenV2>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _cartAnimationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _cartScaleAnimation;
  
  final ScrollController _scrollController = ScrollController();
  final Map<String, int> _cartItems = {};
  bool _isFavorite = false;
  double _cartTotal = 0.0;
  int _cartItemCount = 0;

  List<MenuItem> _menuItems = [];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: PremiumTheme.mediumAnimation,
      vsync: this,
    );
    _cartAnimationController = AnimationController(
      duration: PremiumTheme.fastAnimation,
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
    _cartScaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _cartAnimationController, curve: Curves.elasticOut),
    );
    
    _loadMenuItems();
    _animationController.forward();
    _cartAnimationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _cartAnimationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadMenuItems() {
    _menuItems = MockDataService.getMenuItemsByVendor(widget.vendor.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumTheme.lightGrey,
      body: Stack(
        children: [
          // Main Content
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Hero Header
              _buildHeroHeader(),
              
              // Vendor Info Section
              _buildVendorInfoSection(),
              
              // Menu Items Section
              _buildMenuItemsSection(),
              
              // Bottom spacing for cart
              const SliverToBoxAdapter(
                child: SizedBox(height: 100),
              ),
            ],
          ),
          
          // Sticky Cart Bar
          _buildStickyCartBar(),
        ],
      ),
    );
  }

  Widget _buildHeroHeader() {
    return SliverAppBar(
      expandedHeight: 300,
      floating: false,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: PremiumTheme.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(12),
          boxShadow: PremiumTheme.cardShadow,
        ),
        child: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: PremiumTheme.primaryBlue,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: PremiumTheme.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(12),
            boxShadow: PremiumTheme.cardShadow,
          ),
          child: IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? PremiumTheme.errorRed : PremiumTheme.primaryBlue,
            ),
            onPressed: () {
              setState(() {
                _isFavorite = !_isFavorite;
              });
            },
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: [
            // Background Image
            Positioned.fill(
              child: CachedNetworkImage(
                imageUrl: widget.vendor.imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: PremiumTheme.lightGrey,
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: PremiumTheme.primaryBlue,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: PremiumTheme.lightGrey,
                  child: const Icon(
                    Icons.restaurant,
                    color: PremiumTheme.mediumGrey,
                    size: 80,
                  ),
                ),
              ),
            ),
            // Gradient Overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.3),
                      Colors.black.withOpacity(0.7),
                    ],
                  ),
                ),
              ),
            ),
            // Vendor Info Overlay
            Positioned(
              left: PremiumTheme.spacingL,
              right: PremiumTheme.spacingL,
              bottom: PremiumTheme.spacingL,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.vendor.name,
                    style: PremiumTheme.displaySmall.copyWith(
                      color: PremiumTheme.white,
                      fontWeight: FontWeight.w800,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.5),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: PremiumTheme.warningOrange,
                          borderRadius: BorderRadius.circular(PremiumTheme.radiusSmall),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star,
                              color: PremiumTheme.white,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.vendor.rating.toString(),
                              style: PremiumTheme.labelSmall.copyWith(
                                color: PremiumTheme.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${widget.vendor.reviewCount} reviews)',
                        style: PremiumTheme.bodySmall.copyWith(
                          color: PremiumTheme.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      gradient: PremiumTheme.emeraldGradient,
                      borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                    ),
                    child: Text(
                      '₹1 OFF with Wallet',
                      style: PremiumTheme.labelMedium.copyWith(
                        color: PremiumTheme.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVendorInfoSection() {
    return SliverToBoxAdapter(
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Container(
            margin: const EdgeInsets.all(PremiumTheme.spacingL),
            padding: const EdgeInsets.all(PremiumTheme.spacingL),
            decoration: BoxDecoration(
              color: PremiumTheme.white,
              borderRadius: BorderRadius.circular(PremiumTheme.radiusXLarge),
              boxShadow: PremiumTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Vendor Name
                Text(
                  widget.vendor.name,
                  style: PremiumTheme.headlineMedium.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 24,
                  ),
                ),
                const SizedBox(height: PremiumTheme.spacingM),
                
                // Rating and Reviews
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: PremiumTheme.warningOrange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star,
                            color: PremiumTheme.warningOrange,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.vendor.rating.toString(),
                            style: PremiumTheme.titleMedium.copyWith(
                              color: PremiumTheme.warningOrange,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: PremiumTheme.spacingM),
                    Text(
                      '${widget.vendor.reviewCount} reviews',
                      style: PremiumTheme.bodyMedium.copyWith(
                        color: PremiumTheme.mediumGrey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: PremiumTheme.spacingM),
                
                // Categories/Tags
                Wrap(
                  spacing: PremiumTheme.spacingS,
                  runSpacing: PremiumTheme.spacingS,
                  children: widget.vendor.categories.map((category) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: PremiumTheme.primaryBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                      ),
                      child: Text(
                        _getCategoryDisplayName(category),
                        style: PremiumTheme.labelMedium.copyWith(
                          color: PremiumTheme.primaryBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: PremiumTheme.spacingM),
                
                // Status
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: widget.vendor.isOpen 
                            ? PremiumTheme.successGreen 
                            : PremiumTheme.errorRed,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.vendor.isOpen ? 'Open Now' : 'Closed',
                      style: PremiumTheme.bodyMedium.copyWith(
                        color: widget.vendor.isOpen 
                            ? PremiumTheme.successGreen 
                            : PremiumTheme.errorRed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      '• ${widget.vendor.estimatedPrepTime} min',
                      style: PremiumTheme.bodyMedium.copyWith(
                        color: PremiumTheme.mediumGrey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItemsSection() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Menu Items',
              style: PremiumTheme.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: PremiumTheme.spacingM),
            AnimationLimiter(
              child: Column(
                children: List.generate(_menuItems.length, (index) {
                  final item = _menuItems[index];
                  return AnimationConfiguration.staggeredList(
                    position: index,
                    duration: PremiumTheme.mediumAnimation,
                    child: SlideAnimation(
                      verticalOffset: 50.0,
                      child: FadeInAnimation(
                        child: _buildMenuItemCard(item),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItemCard(MenuItem item) {
    final quantity = _cartItems[item.id] ?? 0;
    final discountedPrice = item.discountedPrice;
    final hasDiscount = item.discountPercentage > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: PremiumTheme.spacingM),
      padding: const EdgeInsets.all(PremiumTheme.spacingM),
      decoration: BoxDecoration(
        color: PremiumTheme.white,
        borderRadius: BorderRadius.circular(PremiumTheme.radiusXLarge),
        boxShadow: PremiumTheme.cardShadow,
      ),
      child: Row(
        children: [
          // Food Image
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(PremiumTheme.radiusLarge),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(PremiumTheme.radiusLarge),
              child: CachedNetworkImage(
                imageUrl: item.imageUrl,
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
                // Item Name
                Text(
                  item.name,
                  style: PremiumTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                
                // Description
                Text(
                  item.description,
                  style: PremiumTheme.bodySmall.copyWith(
                    color: PremiumTheme.mediumGrey,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                
                // Price and Add Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Price
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (hasDiscount) ...[
                          Text(
                            '₹${item.price.toStringAsFixed(2)}',
                            style: PremiumTheme.bodySmall.copyWith(
                              color: PremiumTheme.mediumGrey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          Text(
                            '₹${discountedPrice.toStringAsFixed(2)}',
                            style: PremiumTheme.titleMedium.copyWith(
                              color: PremiumTheme.successGreen,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ] else
                          Text(
                            '₹${item.price.toStringAsFixed(2)}',
                            style: PremiumTheme.titleMedium.copyWith(
                              color: PremiumTheme.primaryBlue,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                    
                    // Add to Cart Button
                    if (quantity == 0)
                      GestureDetector(
                        onTap: () => _addToCart(item),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: PremiumTheme.emeraldGradient,
                            borderRadius: BorderRadius.circular(PremiumTheme.radiusXLarge),
                            boxShadow: PremiumTheme.cardShadow,
                          ),
                          child: Text(
                            'Add',
                            style: PremiumTheme.labelMedium.copyWith(
                              color: PremiumTheme.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: PremiumTheme.primaryBlue,
                          borderRadius: BorderRadius.circular(PremiumTheme.radiusXLarge),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: () => _removeFromCart(item),
                              child: const Icon(
                                Icons.remove,
                                color: PremiumTheme.white,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '$quantity',
                              style: PremiumTheme.labelMedium.copyWith(
                                color: PremiumTheme.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: () => _addToCart(item),
                              child: const Icon(
                                Icons.add,
                                color: PremiumTheme.white,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyCartBar() {
    if (_cartItemCount == 0) return const SizedBox.shrink();

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: AnimatedBuilder(
        animation: _cartScaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _cartScaleAnimation.value,
            child: Container(
              margin: const EdgeInsets.all(PremiumTheme.spacingM),
              padding: const EdgeInsets.all(PremiumTheme.spacingM),
              decoration: BoxDecoration(
                gradient: PremiumTheme.primaryGradient,
                borderRadius: BorderRadius.circular(PremiumTheme.radiusXLarge),
                boxShadow: PremiumTheme.elevatedShadow,
              ),
              child: Row(
                children: [
                  // Cart Icon with Count
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: PremiumTheme.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Stack(
                      children: [
                        const Center(
                          child: Icon(
                            Icons.shopping_cart,
                            color: PremiumTheme.white,
                            size: 24,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: PremiumTheme.errorRed,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: PremiumTheme.white,
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                '$_cartItemCount',
                                style: PremiumTheme.labelSmall.copyWith(
                                  color: PremiumTheme.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: PremiumTheme.spacingM),
                  
                  // Cart Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$_cartItemCount items',
                          style: PremiumTheme.bodyMedium.copyWith(
                            color: PremiumTheme.white.withOpacity(0.9),
                          ),
                        ),
                        Text(
                          '₹${_cartTotal.toStringAsFixed(2)}',
                          style: PremiumTheme.titleLarge.copyWith(
                            color: PremiumTheme.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Checkout Button
                  PremiumButton(
                    text: 'Checkout',
                    type: PremiumButtonType.outline,
                    onPressed: () {
                      _showCheckoutDialog();
                    },
                    isFullWidth: false,
                    textStyle: PremiumTheme.labelMedium.copyWith(
                      color: PremiumTheme.white,
                      fontWeight: FontWeight.w600,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: PremiumTheme.spacingL,
                      vertical: PremiumTheme.spacingM,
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

  void _addToCart(MenuItem item) {
    setState(() {
      _cartItems[item.id] = (_cartItems[item.id] ?? 0) + 1;
      _cartItemCount++;
      _cartTotal += item.discountedPrice;
    });
    
    _animateCart();
    _showAddToCartSnackbar(item.name);
  }

  void _removeFromCart(MenuItem item) {
    if (_cartItems[item.id]! > 0) {
      setState(() {
        _cartItems[item.id] = _cartItems[item.id]! - 1;
        _cartItemCount--;
        _cartTotal -= item.discountedPrice;
        
        if (_cartItems[item.id] == 0) {
          _cartItems.remove(item.id);
        }
      });
      
      _animateCart();
    }
  }

  void _animateCart() {
    _cartAnimationController.reset();
    _cartAnimationController.forward();
  }

  void _showAddToCartSnackbar(String itemName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$itemName added to cart!'),
        backgroundColor: PremiumTheme.successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
        ),
        margin: const EdgeInsets.all(PremiumTheme.spacingM),
      ),
    );
  }

  void _showCheckoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumTheme.radiusXLarge),
        ),
        title: Text(
          'Order Summary',
          style: PremiumTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ..._cartItems.entries.map((entry) {
              final item = _menuItems.firstWhere((item) => item.id == entry.key);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${entry.value}x ${item.name}',
                      style: PremiumTheme.bodyMedium,
                    ),
                    Text(
                      '₹${(item.discountedPrice * entry.value).toStringAsFixed(2)}',
                      style: PremiumTheme.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: PremiumTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '₹${_cartTotal.toStringAsFixed(2)}',
                  style: PremiumTheme.titleMedium.copyWith(
                    color: PremiumTheme.primaryBlue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: PremiumTheme.labelMedium.copyWith(
                color: PremiumTheme.mediumGrey,
              ),
            ),
          ),
          PremiumButton(
            text: 'Place Order',
            type: PremiumButtonType.primary,
            onPressed: () {
              Navigator.pop(context);
              _placeOrder();
            },
            isFullWidth: false,
          ),
        ],
      ),
    );
  }

  void _placeOrder() {
    setState(() {
      _cartItems.clear();
      _cartItemCount = 0;
      _cartTotal = 0.0;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Order placed successfully!'),
        backgroundColor: PremiumTheme.successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
        ),
        margin: const EdgeInsets.all(PremiumTheme.spacingM),
      ),
    );
  }

  String _getCategoryDisplayName(FoodCategory category) {
    switch (category) {
      case FoodCategory.fastFood:
        return 'Fast Food';
      case FoodCategory.healthy:
        return 'Healthy';
      case FoodCategory.vegetarian:
        return 'Vegetarian';
      case FoodCategory.nonVegetarian:
        return 'Non-Veg';
      case FoodCategory.beverages:
        return 'Beverages';
      case FoodCategory.desserts:
        return 'Desserts';
      case FoodCategory.snacks:
        return 'Snacks';
      case FoodCategory.breakfast:
        return 'Breakfast';
      case FoodCategory.lunch:
        return 'Lunch';
      case FoodCategory.dinner:
        return 'Dinner';
    }
  }
}
