import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../theme/premium_theme.dart';
import '../../widgets/premium/premium_card.dart';
import '../../widgets/premium/premium_button.dart';
import '../../widgets/premium/premium_fab.dart';
import '../../services/mock_data_service.dart';
import 'premium_vendor_menu_screen_v2.dart';

class PremiumMainHomeScreenV2 extends StatefulWidget {
  const PremiumMainHomeScreenV2({super.key});

  @override
  State<PremiumMainHomeScreenV2> createState() => _PremiumMainHomeScreenV2State();
}

class _PremiumMainHomeScreenV2State extends State<PremiumMainHomeScreenV2>
    with TickerProviderStateMixin {
  late PageController _bannerController;
  late AnimationController _animationController;
  late AnimationController _cartAnimationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _cartScaleAnimation;
  
  int _currentBannerIndex = 0;
  String _selectedCategory = 'All';
  int _cartItemCount = 0;
  double _walletBalance = 26.72;

  final List<Map<String, dynamic>> _categories = [
    {
      'name': 'All',
      'icon': Icons.apps,
      'color': PremiumTheme.primaryBlue,
    },
    {
      'name': 'Tea',
      'icon': Icons.local_cafe,
      'color': PremiumTheme.warningOrange,
    },
    {
      'name': 'Snacks',
      'icon': Icons.cookie,
      'color': PremiumTheme.purple,
    },
    {
      'name': 'Meals',
      'icon': Icons.restaurant,
      'color': PremiumTheme.emeraldGreen,
    },
    {
      'name': 'Beverages',
      'icon': Icons.local_drink,
      'color': PremiumTheme.secondaryBlue,
    },
    {
      'name': 'Desserts',
      'icon': Icons.cake,
      'color': PremiumTheme.gold,
    },
  ];

  final List<Map<String, dynamic>> _banners = [
    {
      'title': 'Tea ₹9 with Wallet Discount',
      'subtitle': 'Save ₹1 on every tea order',
      'image': 'https://images.unsplash.com/photo-1572442388796-11668a67e53d?w=400',
      'gradient': LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          PremiumTheme.primaryBlue.withOpacity(0.8),
          PremiumTheme.secondaryBlue.withOpacity(0.6),
        ],
      ),
    },
    {
      'title': 'Pizza Special Offer',
      'subtitle': '25% OFF on all pizzas',
      'image': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ca4b?w=400',
      'gradient': LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          PremiumTheme.emeraldGreen.withOpacity(0.8),
          PremiumTheme.successGreen.withOpacity(0.6),
        ],
      ),
    },
    {
      'title': 'Healthy Bites',
      'subtitle': 'Fresh salads & smoothies',
      'image': 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400',
      'gradient': LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          PremiumTheme.warningOrange.withOpacity(0.8),
          PremiumTheme.gold.withOpacity(0.6),
        ],
      ),
    },
    {
      'title': 'Sweet Treats',
      'subtitle': 'Desserts & ice cream',
      'image': 'https://images.unsplash.com/photo-1551024506-0bccd828d307?w=400',
      'gradient': LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          PremiumTheme.purple.withOpacity(0.8),
          PremiumTheme.gold.withOpacity(0.6),
        ],
      ),
    },
  ];

  @override
  void initState() {
    super.initState();
    _bannerController = PageController();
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
    
    _animationController.forward();
    _cartAnimationController.forward();
  }

  @override
  void dispose() {
    _bannerController.dispose();
    _animationController.dispose();
    _cartAnimationController.dispose();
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
                // Top App Bar
                _buildSliverAppBar(),
                
                // Content
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Wallet Card
                      _buildWalletCard(),
                      
                      const SizedBox(height: PremiumTheme.spacingL),
                      
                      // Banner Section
                      _buildBannerSection(),
                      
                      const SizedBox(height: PremiumTheme.spacingL),
                      
                      // Categories Section
                      _buildCategoriesSection(),
                      
                      const SizedBox(height: PremiumTheme.spacingL),
                      
                      // Vendors Section
                      _buildVendorsSection(),
                      
                      const SizedBox(height: 100), // Space for FAB
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: _buildFloatingCartButton(),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: PremiumTheme.white,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                PremiumTheme.primaryBlue,
                PremiumTheme.primaryBlue.withOpacity(0.9),
                PremiumTheme.secondaryBlue.withOpacity(0.8),
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(PremiumTheme.spacingL),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // App Logo/Title
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: PremiumTheme.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: PremiumTheme.elevatedShadow,
                        ),
                        child: const Icon(
                          Icons.restaurant,
                          color: PremiumTheme.primaryBlue,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: PremiumTheme.spacingM),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Campus Food',
                            style: PremiumTheme.headlineMedium.copyWith(
                              color: PremiumTheme.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                            ),
                          ),
                          Text(
                            'Good Morning!',
                            style: PremiumTheme.bodySmall.copyWith(
                              color: PremiumTheme.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  
                  // Profile Avatar
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: PremiumTheme.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: PremiumTheme.elevatedShadow,
                      border: Border.all(
                        color: PremiumTheme.white.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.person,
                      color: PremiumTheme.primaryBlue,
                      size: 28,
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

  Widget _buildWalletCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              PremiumTheme.primaryBlue,
              PremiumTheme.primaryBlue.withOpacity(0.8),
              PremiumTheme.secondaryBlue.withOpacity(0.9),
            ],
          ),
          borderRadius: BorderRadius.circular(PremiumTheme.radiusXLarge),
          boxShadow: PremiumTheme.elevatedShadow,
        ),
        padding: const EdgeInsets.all(PremiumTheme.spacingL),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: PremiumTheme.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: PremiumTheme.white.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: const Icon(
                Icons.account_balance_wallet,
                color: PremiumTheme.white,
                size: 28,
              ),
            ),
            const SizedBox(width: PremiumTheme.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Wallet Balance',
                    style: PremiumTheme.bodyMedium.copyWith(
                      color: PremiumTheme.white.withOpacity(0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${_walletBalance.toStringAsFixed(2)}',
                    style: PremiumTheme.displayMedium.copyWith(
                      color: PremiumTheme.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 28,
                    ),
                  ),
                ],
              ),
            ),
            PremiumButton(
              text: 'Top Up',
              type: PremiumButtonType.outline,
              onPressed: () {
                _showTopUpDialog();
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
    ).animate().fadeIn(
      delay: const Duration(milliseconds: 200),
      duration: PremiumTheme.mediumAnimation,
    ).slideY(
      begin: 0.2,
      end: 0,
      duration: PremiumTheme.mediumAnimation,
    );
  }

  Widget _buildBannerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
          child: Text(
            'Special Offers',
            style: PremiumTheme.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
        ),
        const SizedBox(height: PremiumTheme.spacingM),
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: _bannerController,
            onPageChanged: (index) {
              setState(() {
                _currentBannerIndex = index;
              });
            },
            itemCount: _banners.length,
            itemBuilder: (context, index) {
              final banner = _banners[index];
              return Padding(
                padding: EdgeInsets.only(
                  left: PremiumTheme.spacingL,
                  right: index == _banners.length - 1 ? PremiumTheme.spacingL : PremiumTheme.spacingM,
                ),
                child: GestureDetector(
                  onTap: () {
                    // Handle banner tap
                    _showBannerDetails(banner);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(PremiumTheme.radiusXLarge),
                      boxShadow: PremiumTheme.elevatedShadow,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(PremiumTheme.radiusXLarge),
                      child: Stack(
                        children: [
                          // Background Image
                          Positioned.fill(
                            child: CachedNetworkImage(
                              imageUrl: banner['image'],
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
                                  Icons.image_not_supported,
                                  color: PremiumTheme.mediumGrey,
                                ),
                              ),
                            ),
                          ),
                          // Gradient Overlay
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: banner['gradient'],
                              ),
                            ),
                          ),
                          // Content
                          Positioned(
                            left: PremiumTheme.spacingL,
                            right: PremiumTheme.spacingL,
                            bottom: PremiumTheme.spacingL,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  banner['title'],
                                  style: PremiumTheme.titleLarge.copyWith(
                                    color: PremiumTheme.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 22,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  banner['subtitle'],
                                  style: PremiumTheme.bodyMedium.copyWith(
                                    color: PremiumTheme.white.withOpacity(0.9),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: PremiumTheme.spacingM),
        // Page Indicator
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(_banners.length, (index) {
              return AnimatedContainer(
                duration: PremiumTheme.fastAnimation,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentBannerIndex == index ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentBannerIndex == index 
                      ? PremiumTheme.primaryBlue 
                      : PremiumTheme.mediumGrey,
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ),
      ],
    ).animate().fadeIn(
      delay: const Duration(milliseconds: 400),
      duration: PremiumTheme.mediumAnimation,
    ).slideY(
      begin: 0.2,
      end: 0,
      duration: PremiumTheme.mediumAnimation,
    );
  }

  Widget _buildCategoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
          child: Text(
            'Categories',
            style: PremiumTheme.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
        ),
        const SizedBox(height: PremiumTheme.spacingM),
        SizedBox(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final category = _categories[index];
              final isSelected = _selectedCategory == category['name'];
              
              return Padding(
                padding: EdgeInsets.only(
                  right: index < _categories.length - 1 ? PremiumTheme.spacingM : 0,
                ),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedCategory = category['name'];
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
                          ? category['color']
                          : PremiumTheme.white,
                      borderRadius: BorderRadius.circular(PremiumTheme.radiusXLarge),
                      boxShadow: isSelected 
                          ? PremiumTheme.elevatedShadow
                          : PremiumTheme.cardShadow,
                      border: isSelected 
                          ? null
                          : Border.all(
                              color: PremiumTheme.lightGrey,
                              width: 1,
                            ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          category['icon'],
                          color: isSelected 
                              ? PremiumTheme.white
                              : category['color'],
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          category['name'],
                          style: PremiumTheme.labelMedium.copyWith(
                            color: isSelected 
                                ? PremiumTheme.white
                                : PremiumTheme.darkGrey,
                            fontWeight: isSelected 
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ).animate().fadeIn(
      delay: const Duration(milliseconds: 600),
      duration: PremiumTheme.mediumAnimation,
    ).slideY(
      begin: 0.2,
      end: 0,
      duration: PremiumTheme.mediumAnimation,
    );
  }

  Widget _buildVendorsSection() {
    final vendors = MockDataService.getVendors();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Nearby Vendors',
                style: PremiumTheme.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                ),
              ),
              TextButton(
                onPressed: () {
                  // View all vendors
                },
                child: Text(
                  'View All',
                  style: PremiumTheme.labelMedium.copyWith(
                    color: PremiumTheme.primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: PremiumTheme.spacingM),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
          child: AnimationLimiter(
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: PremiumTheme.spacingM,
                mainAxisSpacing: PremiumTheme.spacingM,
                childAspectRatio: 0.85,
              ),
              itemCount: vendors.length,
              itemBuilder: (context, index) {
                final vendor = vendors[index];
                return AnimationConfiguration.staggeredGrid(
                  position: index,
                  duration: PremiumTheme.mediumAnimation,
                  columnCount: 2,
                  child: ScaleAnimation(
                    scale: 0.9,
                    child: FadeInAnimation(
                      child: _buildVendorCard(vendor),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    ).animate().fadeIn(
      delay: const Duration(milliseconds: 800),
      duration: PremiumTheme.mediumAnimation,
    ).slideY(
      begin: 0.2,
      end: 0,
      duration: PremiumTheme.mediumAnimation,
    );
  }

  Widget _buildVendorCard(dynamic vendor) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                PremiumVendorMenuScreenV2(vendor: vendor),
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
      child: Container(
        decoration: BoxDecoration(
          color: PremiumTheme.white,
          borderRadius: BorderRadius.circular(PremiumTheme.radiusXLarge),
          boxShadow: PremiumTheme.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Vendor Image
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(PremiumTheme.radiusXLarge),
                    topRight: Radius.circular(PremiumTheme.radiusXLarge),
                  ),
                ),
                child: Stack(
                  children: [
                    // Image
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(PremiumTheme.radiusXLarge),
                          topRight: Radius.circular(PremiumTheme.radiusXLarge),
                        ),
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
                              size: 40,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Status Badge
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: vendor.isOpen 
                              ? PremiumTheme.successGreen
                              : PremiumTheme.errorRed,
                          borderRadius: BorderRadius.circular(PremiumTheme.radiusSmall),
                          boxShadow: PremiumTheme.cardShadow,
                        ),
                        child: Text(
                          vendor.isOpen ? 'Open' : 'Closed',
                          style: PremiumTheme.labelSmall.copyWith(
                            color: PremiumTheme.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    // Discount Badge
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: PremiumTheme.emeraldGradient,
                          borderRadius: BorderRadius.circular(PremiumTheme.radiusSmall),
                          boxShadow: PremiumTheme.cardShadow,
                        ),
                        child: Text(
                          '₹1 OFF',
                          style: PremiumTheme.labelSmall.copyWith(
                            color: PremiumTheme.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Vendor Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(PremiumTheme.spacingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vendor.name,
                      style: PremiumTheme.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          size: 16,
                          color: PremiumTheme.warningOrange,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          vendor.rating.toString(),
                          style: PremiumTheme.bodySmall.copyWith(
                            color: PremiumTheme.darkGrey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${vendor.reviewCount})',
                          style: PremiumTheme.bodySmall.copyWith(
                            color: PremiumTheme.mediumGrey,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: PremiumTheme.successGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(PremiumTheme.radiusSmall),
                      ),
                      child: Text(
                        '${vendor.estimatedPrepTime} min',
                        style: PremiumTheme.labelSmall.copyWith(
                          color: PremiumTheme.successGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingCartButton() {
    return AnimatedBuilder(
      animation: _cartScaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _cartScaleAnimation.value,
          child: Stack(
            children: [
              PremiumFAB(
                icon: Icons.shopping_cart,
                tooltip: 'View Cart',
                onPressed: () {
                  _addToCart();
                },
                backgroundColor: PremiumTheme.primaryBlue,
              ).animate().scale(
                delay: const Duration(milliseconds: 1000),
                duration: PremiumTheme.mediumAnimation,
                curve: Curves.elasticOut,
              ),
              if (_cartItemCount > 0)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      gradient: PremiumTheme.emeraldGradient,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: PremiumTheme.white, width: 2),
                      boxShadow: PremiumTheme.cardShadow,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 24,
                      minHeight: 24,
                    ),
                    child: Text(
                      '$_cartItemCount',
                      style: PremiumTheme.labelSmall.copyWith(
                        color: PremiumTheme.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ).animate().scale(
                  delay: const Duration(milliseconds: 1200),
                  duration: PremiumTheme.fastAnimation,
                  curve: Curves.elasticOut,
                ),
            ],
          ),
        );
      },
    );
  }

  void _addToCart() {
    setState(() {
      _cartItemCount++;
    });
    
    // Animate cart button
    _cartAnimationController.reset();
    _cartAnimationController.forward();
    
    // Show snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Item added to cart! Total: $_cartItemCount'),
        backgroundColor: PremiumTheme.successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
        ),
        margin: const EdgeInsets.all(PremiumTheme.spacingM),
      ),
    );
  }

  void _showTopUpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumTheme.radiusXLarge),
        ),
        title: Text(
          'Top Up Wallet',
          style: PremiumTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Current Balance: ₹${_walletBalance.toStringAsFixed(2)}',
              style: PremiumTheme.bodyMedium.copyWith(
                color: PremiumTheme.mediumGrey,
              ),
            ),
            const SizedBox(height: PremiumTheme.spacingL),
            Text(
              'Select amount to add:',
              style: PremiumTheme.bodyMedium,
            ),
            const SizedBox(height: PremiumTheme.spacingM),
            Wrap(
              spacing: PremiumTheme.spacingM,
              runSpacing: PremiumTheme.spacingM,
              children: [50, 100, 200, 500].map((amount) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _walletBalance += amount;
                    });
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('₹$amount added to wallet!'),
                        backgroundColor: PremiumTheme.successGreen,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: PremiumTheme.spacingL,
                      vertical: PremiumTheme.spacingM,
                    ),
                    decoration: BoxDecoration(
                      color: PremiumTheme.primaryBlue,
                      borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                    ),
                    child: Text(
                      '₹$amount',
                      style: PremiumTheme.labelMedium.copyWith(
                        color: PremiumTheme.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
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
        ],
      ),
    );
  }

  void _showBannerDetails(Map<String, dynamic> banner) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PremiumTheme.radiusXLarge),
        ),
        title: Text(
          banner['title'],
          style: PremiumTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          banner['subtitle'],
          style: PremiumTheme.bodyMedium,
        ),
        actions: [
          PremiumButton(
            text: 'View Offers',
            type: PremiumButtonType.primary,
            onPressed: () {
              Navigator.pop(context);
              // Navigate to offers screen
            },
            isFullWidth: false,
          ),
          const SizedBox(width: PremiumTheme.spacingM),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: PremiumTheme.labelMedium.copyWith(
                color: PremiumTheme.mediumGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
