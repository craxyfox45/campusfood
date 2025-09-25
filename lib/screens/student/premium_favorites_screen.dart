import 'package:flutter/material.dart';
import '../../theme/premium_theme.dart';
import '../../widgets/premium/premium_card.dart';
import '../../widgets/premium/premium_button.dart';

class PremiumFavoritesScreen extends StatefulWidget {
  const PremiumFavoritesScreen({super.key});

  @override
  State<PremiumFavoritesScreen> createState() => _PremiumFavoritesScreenState();
}

class _PremiumFavoritesScreenState extends State<PremiumFavoritesScreen> {
  final List<Map<String, dynamic>> _favoriteItems = [
    {
      'id': '1',
      'name': 'Chicken Burger',
      'vendor': 'Campus Cafe',
      'price': 12.99,
      'image': 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=300',
      'rating': 4.5,
    },
    {
      'id': '2',
      'name': 'Caesar Salad',
      'vendor': 'Healthy Bites',
      'price': 8.99,
      'image': 'https://images.unsplash.com/photo-1546793665-c74683f339c1?w=300',
      'rating': 4.8,
    },
    {
      'id': '3',
      'name': 'Margherita Pizza',
      'vendor': 'Pizza Corner',
      'price': 15.99,
      'image': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ca4b?w=300',
      'rating': 4.3,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumTheme.lightGrey,
      appBar: AppBar(
        title: const Text('Favorites'),
        backgroundColor: PremiumTheme.primaryBlue,
        foregroundColor: PremiumTheme.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Search feature coming soon!'),
                  backgroundColor: PremiumTheme.primaryBlue,
                ),
              );
            },
          ),
        ],
      ),
      body: _favoriteItems.isEmpty ? _buildEmptyState() : _buildFavoritesList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(PremiumTheme.spacingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border,
              size: 100,
              color: PremiumTheme.mediumGrey,
            ),
            const SizedBox(height: PremiumTheme.spacingL),
            Text(
              'No Favorites Yet',
              style: PremiumTheme.headlineSmall.copyWith(
                fontWeight: FontWeight.w600,
                color: PremiumTheme.mediumGrey,
              ),
            ),
            const SizedBox(height: PremiumTheme.spacingM),
            Text(
              'Start adding items to your favorites by tapping the heart icon on any menu item.',
              style: PremiumTheme.bodyMedium.copyWith(
                color: PremiumTheme.mediumGrey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: PremiumTheme.spacingXL),
            PremiumButton(
              text: 'Browse Menu',
              onPressed: () {
                Navigator.pop(context);
                // Navigate to home screen
              },
              icon: Icons.restaurant_menu,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoritesList() {
    return ListView.builder(
      padding: const EdgeInsets.all(PremiumTheme.spacingL),
      itemCount: _favoriteItems.length,
      itemBuilder: (context, index) {
        final item = _favoriteItems[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: PremiumTheme.spacingM),
          child: PremiumCard(
            child: Row(
              children: [
                // Food Image
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                    image: DecorationImage(
                      image: NetworkImage(item['image']),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                
                const SizedBox(width: PremiumTheme.spacingM),
                
                // Food Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['name'],
                        style: PremiumTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['vendor'],
                        style: PremiumTheme.bodySmall.copyWith(
                          color: PremiumTheme.mediumGrey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.star,
                            size: 16,
                            color: PremiumTheme.warningOrange,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            item['rating'].toString(),
                            style: PremiumTheme.bodySmall.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '\$${item['price'].toStringAsFixed(2)}',
                            style: PremiumTheme.titleMedium.copyWith(
                              color: PremiumTheme.primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(width: PremiumTheme.spacingM),
                
                // Actions
                Column(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.favorite, color: PremiumTheme.errorRed),
                      onPressed: () {
                        _removeFavorite(item['id']);
                      },
                    ),
                    PremiumButton(
                      text: 'Order',
                      type: PremiumButtonType.outline,
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Ordering ${item['name']}...'),
                            backgroundColor: PremiumTheme.successGreen,
                          ),
                        );
                      },
                      padding: const EdgeInsets.symmetric(
                        horizontal: PremiumTheme.spacingS,
                        vertical: PremiumTheme.spacingXS,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _removeFavorite(String itemId) {
    setState(() {
      _favoriteItems.removeWhere((item) => item['id'] == itemId);
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Removed from favorites'),
        backgroundColor: PremiumTheme.errorRed,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
