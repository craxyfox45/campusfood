import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../theme/premium_theme.dart';
import '../../widgets/premium/premium_card.dart';
import '../../models/vendor.dart';
import '../../services/mock_data_service.dart';
import '../../providers/cart_provider.dart';
import '../student/premium_cart_screen.dart';

class PremiumVendorMenuScreen extends StatefulWidget {
  final Vendor vendor;

  const PremiumVendorMenuScreen({
    super.key,
    required this.vendor,
  });

  @override
  State<PremiumVendorMenuScreen> createState() => _PremiumVendorMenuScreenState();
}

class _PremiumVendorMenuScreenState extends State<PremiumVendorMenuScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';
  
  final List<String> _categories = [
    'All',
    'Tea & Coffee',
    'Snacks',
    'Meals',
    'Beverages',
    'Desserts',
  ];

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
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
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
                // App Bar with Hero
                _buildSliverAppBar(),
                
                // Content
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Vendor Info
                      _buildVendorInfo(),
                      
                      const SizedBox(height: PremiumTheme.spacingL),
                      
                      // Search Bar
                      _buildSearchBar(),
                      
                      const SizedBox(height: PremiumTheme.spacingL),
                      
                      // Categories
                      _buildCategories(),
                      
                      const SizedBox(height: PremiumTheme.spacingL),
                      
                      // Menu Items
                      _buildMenuItems(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 200,
      floating: false,
      pinned: true,
      backgroundColor: PremiumTheme.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios),
        onPressed: () => Navigator.pop(context),
      ),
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
                      Colors.black.withOpacity(0.7),
                    ],
                  ),
                ),
              ),
            ),
            // Content
            Positioned.fill(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(PremiumTheme.spacingL),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.vendor.name,
                        style: PremiumTheme.headlineLarge.copyWith(
                          color: PremiumTheme.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.vendor.description,
                        style: PremiumTheme.bodyLarge.copyWith(
                          color: PremiumTheme.white.withOpacity(0.9),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: PremiumTheme.spacingS,
                              vertical: PremiumTheme.spacingXS,
                            ),
                            decoration: BoxDecoration(
                              color: PremiumTheme.warningOrange.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(PremiumTheme.radiusSmall),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.star,
                                  size: 14,
                                  color: PremiumTheme.warningOrange,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  widget.vendor.rating.toString(),
                                  style: PremiumTheme.labelSmall.copyWith(
                                    color: PremiumTheme.warningOrange,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: PremiumTheme.spacingS),
                          Text(
                            '(${widget.vendor.reviewCount} reviews)',
                            style: PremiumTheme.bodySmall.copyWith(
                              color: PremiumTheme.white.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVendorInfo() {
    return Padding(
      padding: const EdgeInsets.all(PremiumTheme.spacingL),
      child: PremiumCard(
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: PremiumTheme.primaryBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Icon(
                Icons.access_time,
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
                    'Delivery Time',
                    style: PremiumTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.vendor.estimatedPrepTime} minutes',
                    style: PremiumTheme.bodyMedium.copyWith(
                      color: PremiumTheme.mediumGrey,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: PremiumTheme.spacingM,
                vertical: PremiumTheme.spacingS,
              ),
              decoration: BoxDecoration(
                color: widget.vendor.isOpen 
                    ? PremiumTheme.successGreen.withOpacity(0.1)
                    : PremiumTheme.errorRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
              ),
              child: Text(
                widget.vendor.isOpen ? 'Open' : 'Closed',
                style: PremiumTheme.labelMedium.copyWith(
                  color: widget.vendor.isOpen 
                      ? PremiumTheme.successGreen
                      : PremiumTheme.errorRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(
      delay: const Duration(milliseconds: 200),
      duration: PremiumTheme.mediumAnimation,
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        padding: const EdgeInsets.symmetric(
          horizontal: PremiumTheme.spacingM,
          vertical: PremiumTheme.spacingS,
        ),
        child: Row(
          children: [
            Icon(
              Icons.search,
              color: PremiumTheme.mediumGrey,
              size: 24,
            ),
            const SizedBox(width: PremiumTheme.spacingM),
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search menu items...',
                  border: InputBorder.none,
                  hintStyle: PremiumTheme.bodyMedium.copyWith(
                    color: PremiumTheme.mediumGrey,
                  ),
                ),
                style: PremiumTheme.bodyMedium,
              ),
            ),
            if (_searchController.text.isNotEmpty)
              IconButton(
                icon: Icon(
                  Icons.clear,
                  color: PremiumTheme.mediumGrey,
                  size: 20,
                ),
                onPressed: () {
                  _searchController.clear();
                  setState(() {});
                },
              ),
          ],
        ),
      ),
    ).animate().fadeIn(
      delay: const Duration(milliseconds: 400),
      duration: PremiumTheme.mediumAnimation,
    );
  }

  Widget _buildCategories() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Categories',
            style: PremiumTheme.titleLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: PremiumTheme.spacingM),
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category;
                
                return Padding(
                  padding: EdgeInsets.only(
                    right: index < _categories.length - 1 ? PremiumTheme.spacingM : 0,
                  ),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                    child: AnimatedContainer(
                      duration: PremiumTheme.fastAnimation,
                      curve: Curves.easeInOut,
                      padding: const EdgeInsets.symmetric(
                        horizontal: PremiumTheme.spacingL,
                        vertical: PremiumTheme.spacingM,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? PremiumTheme.primaryBlue
                            : PremiumTheme.white,
                        borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                        boxShadow: isSelected 
                            ? PremiumTheme.cardShadow
                            : null,
                      ),
                      child: Text(
                        category,
                        style: PremiumTheme.labelMedium.copyWith(
                          color: isSelected 
                              ? PremiumTheme.white
                              : PremiumTheme.mediumGrey,
                          fontWeight: isSelected 
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ).animate().fadeIn(
      delay: const Duration(milliseconds: 600),
      duration: PremiumTheme.mediumAnimation,
    );
  }

  Widget _buildMenuItems() {
    final menuItems = MockDataService.getMenuItemsByVendor(widget.vendor.id);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Menu Items',
            style: PremiumTheme.titleLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: PremiumTheme.spacingM),
          AnimationLimiter(
            child: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: menuItems.length,
              itemBuilder: (context, index) {
                final item = menuItems[index];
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
              },
            ),
          ),
        ],
      ),
    ).animate().fadeIn(
      delay: const Duration(milliseconds: 800),
      duration: PremiumTheme.mediumAnimation,
    );
  }

  Widget _buildMenuItemCard(dynamic item) {
    return PremiumCard(
      margin: const EdgeInsets.only(bottom: PremiumTheme.spacingM),
      child: Row(
        children: [
          // Food Image
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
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
                Text(
                  item.name,
                  style: PremiumTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.description,
                  style: PremiumTheme.bodySmall.copyWith(
                    color: PremiumTheme.mediumGrey,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '₹${item.price.toStringAsFixed(2)}',
                      style: PremiumTheme.titleMedium.copyWith(
                        color: PremiumTheme.primaryBlue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (item.discountPercentage > 0) ...[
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
                          '${item.discountPercentage.toStringAsFixed(0)}% OFF',
                          style: PremiumTheme.labelSmall.copyWith(
                            color: PremiumTheme.successGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          
          // Add Button
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: PremiumTheme.primaryBlue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: IconButton(
              icon: const Icon(
                Icons.add,
                color: PremiumTheme.white,
                size: 20,
              ),
              onPressed: () {
                // Add to cart
                final cartProvider = Provider.of<CartProvider>(context, listen: false);
                cartProvider.addItem(item);
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${item.name} added to cart!'),
                    backgroundColor: PremiumTheme.successGreen,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        return Stack(
          children: [
            FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        const PremiumCartScreen(),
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
              backgroundColor: PremiumTheme.primaryBlue,
              child: const Icon(
                Icons.shopping_cart,
                color: PremiumTheme.white,
              ),
            ),
            if (cartProvider.itemCount > 0)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: PremiumTheme.errorRed,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 20,
                    minHeight: 20,
                  ),
                  child: Text(
                    '${cartProvider.itemCount}',
                    style: PremiumTheme.labelSmall.copyWith(
                      color: PremiumTheme.white,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
