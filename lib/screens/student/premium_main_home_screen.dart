import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../theme/premium_theme.dart';
import '../../widgets/premium/premium_card.dart';
import '../../widgets/premium/premium_button.dart';
import '../../widgets/premium/premium_fab.dart';
import '../../services/mock_data_service.dart';

class PremiumMainHomeScreen extends StatefulWidget {
  const PremiumMainHomeScreen({super.key});

  @override
  State<PremiumMainHomeScreen> createState() => _PremiumMainHomeScreenState();
}

class _PremiumMainHomeScreenState extends State<PremiumMainHomeScreen>
    with TickerProviderStateMixin {
  late PageController _bannerController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  int _currentBannerIndex = 0;
  String _selectedCategory = 'All';
  int _cartItemCount = 0;

  final List<String> _categories = [
    'All',
    'Tea & Coffee',
    'Snacks',
    'Meals',
    'Beverages',
    'Desserts',
  ];

  final List<Map<String, dynamic>> _banners = [
    {
      'title': 'Tea ₹9 with Wallet Discount',
      'subtitle': 'Save ₹1 on every tea order',
      'image': 'https://images.unsplash.com/photo-1572442388796-11668a67e53d?w=400',
      'color': PremiumTheme.primaryBlue,
    },
    {
      'title': 'Pizza Special Offer',
      'subtitle': '25% OFF on all pizzas',
      'image': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ca4b?w=400',
      'color': PremiumTheme.successGreen,
    },
    {
      'title': 'Healthy Bites',
      'subtitle': 'Fresh salads & smoothies',
      'image': 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400',
      'color': PremiumTheme.warningOrange,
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
    _bannerController.dispose();
    _animationController.dispose();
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
      expandedHeight: 100,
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
                PremiumTheme.primaryBlue.withOpacity(0.8),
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
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: PremiumTheme.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: PremiumTheme.cardShadow,
                        ),
                        child: const Icon(
                          Icons.restaurant,
                          color: PremiumTheme.primaryBlue,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: PremiumTheme.spacingM),
                      Text(
                        'Campus Food',
                        style: PremiumTheme.headlineMedium.copyWith(
                          color: PremiumTheme.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  
                  // Profile Avatar
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: PremiumTheme.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: PremiumTheme.cardShadow,
                    ),
                    child: const Icon(
                      Icons.person,
                      color: PremiumTheme.primaryBlue,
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

  Widget _buildWalletCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                PremiumTheme.primaryBlue,
                PremiumTheme.primaryBlue.withOpacity(0.8),
              ],
            ),
            borderRadius: BorderRadius.circular(PremiumTheme.radiusLarge),
          ),
          padding: const EdgeInsets.all(PremiumTheme.spacingL),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: PremiumTheme.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Icon(
                  Icons.account_balance_wallet,
                  color: PremiumTheme.white,
                  size: 24,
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
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹26.72',
                      style: PremiumTheme.headlineLarge.copyWith(
                        color: PremiumTheme.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              PremiumButton(
                text: 'Top Up',
                type: PremiumButtonType.outline,
                onPressed: () {
                  // Handle top up
                },
                isFullWidth: false,
                textStyle: PremiumTheme.labelMedium.copyWith(
                  color: PremiumTheme.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(
      delay: const Duration(milliseconds: 200),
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
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: PremiumTheme.spacingM),
        SizedBox(
          height: 160,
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
                child: PremiumCard(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(PremiumTheme.radiusLarge),
                      image: DecorationImage(
                        image: NetworkImage(banner['image']),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(PremiumTheme.radiusLarge),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            (banner['color'] as Color).withOpacity(0.8),
                          ],
                        ),
                      ),
                      padding: const EdgeInsets.all(PremiumTheme.spacingL),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            banner['title'],
                            style: PremiumTheme.titleLarge.copyWith(
                              color: PremiumTheme.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            banner['subtitle'],
                            style: PremiumTheme.bodyMedium.copyWith(
                              color: PremiumTheme.white.withOpacity(0.9),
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
              return Container(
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
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: PremiumTheme.spacingM),
        SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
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
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getCategoryIcon(category),
                          color: isSelected 
                              ? PremiumTheme.white
                              : PremiumTheme.mediumGrey,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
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
                  fontWeight: FontWeight.w600,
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
    );
  }

  Widget _buildVendorCard(dynamic vendor) {
    return GestureDetector(
      onTap: () {
        // Navigate to vendor menu
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Opening ${vendor.name} menu...'),
            backgroundColor: PremiumTheme.primaryBlue,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
            ),
          ),
        );
      },
      child: PremiumCard(
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vendor Image
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                image: DecorationImage(
                  image: NetworkImage(vendor.imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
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
                ],
              ),
            ),
          ),
          
          const SizedBox(height: PremiumTheme.spacingS),
          
          // Vendor Info
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vendor.name,
                  style: PremiumTheme.titleSmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.star,
                      size: 14,
                      color: PremiumTheme.warningOrange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      vendor.rating.toString(),
                      style: PremiumTheme.bodySmall.copyWith(
                        color: PremiumTheme.mediumGrey,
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
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: PremiumTheme.successGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(PremiumTheme.radiusSmall),
                  ),
                  child: Text(
                    '₹1 OFF',
                    style: PremiumTheme.labelSmall.copyWith(
                      color: PremiumTheme.successGreen,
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

  Widget _buildFloatingCartButton() {
    return Stack(
      children: [
        PremiumFAB(
          icon: Icons.shopping_cart,
          tooltip: 'View Cart',
          onPressed: () {
            // Navigate to cart
            setState(() {
              _cartItemCount++;
            });
          },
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
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: PremiumTheme.errorRed,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: PremiumTheme.white, width: 2),
              ),
              constraints: const BoxConstraints(
                minWidth: 20,
                minHeight: 20,
              ),
              child: Text(
                '$_cartItemCount',
                style: PremiumTheme.labelSmall.copyWith(
                  color: PremiumTheme.white,
                  fontWeight: FontWeight.w600,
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
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'All':
        return Icons.apps;
      case 'Tea & Coffee':
        return Icons.local_cafe;
      case 'Snacks':
        return Icons.cookie;
      case 'Meals':
        return Icons.restaurant;
      case 'Beverages':
        return Icons.local_drink;
      case 'Desserts':
        return Icons.cake;
      default:
        return Icons.fastfood;
    }
  }
}
