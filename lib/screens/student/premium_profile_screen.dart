import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../theme/premium_theme.dart';
import '../../widgets/premium/premium_card.dart';
import '../../widgets/premium/premium_button.dart';
import '../../providers/auth_provider.dart';
import '../../constants/app_constants.dart';
import 'premium_edit_profile_screen.dart';
import 'premium_wallet_screen.dart';
import 'premium_orders_screen.dart';
import 'premium_favorites_screen.dart';
import 'premium_notifications_screen.dart';
import 'premium_help_support_screen.dart';
import 'premium_settings_screen.dart';

class PremiumProfileScreen extends StatefulWidget {
  const PremiumProfileScreen({super.key});

  @override
  State<PremiumProfileScreen> createState() => _PremiumProfileScreenState();
}

class _PremiumProfileScreenState extends State<PremiumProfileScreen>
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
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    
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
      body: SafeArea(
        child: Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            final user = authProvider.currentUser;
            
            if (user == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.person_off,
                      size: 100,
                      color: PremiumTheme.mediumGrey,
                    ),
                    const SizedBox(height: PremiumTheme.spacingL),
                    Text(
                      'Please Login First',
                      style: PremiumTheme.headlineSmall.copyWith(
                        color: PremiumTheme.mediumGrey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: PremiumTheme.spacingM),
                    PremiumButton(
                      text: 'Go to Login',
                      onPressed: () {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/',
                          (route) => false,
                        );
                      },
                    ),
                  ],
                ),
              );
            }
            
            return FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: CustomScrollView(
                  slivers: [
                    // App Bar
                    _buildSliverAppBar(),
                    
                    // Content
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Profile Header
                          _buildProfileHeader(user),
                          
                          const SizedBox(height: PremiumTheme.spacingL),
                          
                          // Profile Options
                          _buildProfileOptions(),
                          
                          const SizedBox(height: PremiumTheme.spacingL),
                          
                          // App Info
                          _buildAppInfo(),
                          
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
                        'Profile',
                        style: PremiumTheme.titleLarge.copyWith(
                          color: PremiumTheme.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Manage your account & preferences',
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
                      Icons.person,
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

  Widget _buildProfileHeader(user) {
    return Padding(
      padding: const EdgeInsets.all(PremiumTheme.spacingL),
      child: PremiumCard(
        child: Column(
          children: [
            // Profile Avatar
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: PremiumTheme.primaryGradient,
                borderRadius: BorderRadius.circular(50),
                boxShadow: PremiumTheme.elevatedShadow,
              ),
              child: user.profileImage != null && user.profileImage!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(50),
                      child: Image.network(
                        user.profileImage!,
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.person,
                            size: 50,
                            color: PremiumTheme.white,
                          );
                        },
                      ),
                    )
                  : const Icon(
                      Icons.person,
                      size: 50,
                      color: PremiumTheme.white,
                    ),
            ),
            
            const SizedBox(height: PremiumTheme.spacingL),
            
            // User Info
            Text(
              user.name,
              style: PremiumTheme.headlineMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            
            const SizedBox(height: PremiumTheme.spacingXS),
            
            Text(
              user.email,
              style: PremiumTheme.bodyMedium.copyWith(
                color: PremiumTheme.mediumGrey,
              ),
            ),
            
            const SizedBox(height: PremiumTheme.spacingXS),
            
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: PremiumTheme.spacingM,
                vertical: PremiumTheme.spacingXS,
              ),
              decoration: BoxDecoration(
                color: PremiumTheme.successGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(PremiumTheme.radiusSmall),
              ),
              child: Text(
                user.userType.toString().split('.').last.toUpperCase(),
                style: PremiumTheme.labelSmall.copyWith(
                  color: PremiumTheme.successGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            
            const SizedBox(height: PremiumTheme.spacingL),
            
            // Edit Profile Button
            PremiumButton(
              text: 'Edit Profile',
              type: PremiumButtonType.outline,
              onPressed: () {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        const PremiumEditProfileScreen(),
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
              icon: Icons.edit,
            ),
          ],
        ),
      ),
    ).animate().fadeIn(
      delay: const Duration(milliseconds: 200),
      duration: PremiumTheme.mediumAnimation,
    );
  }

  Widget _buildProfileOptions() {
    final options = [
      _ProfileOption(
        icon: Icons.account_balance_wallet,
        title: 'Wallet',
        subtitle: 'Manage your balance',
        color: PremiumTheme.emeraldGreen,
        onTap: () {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const PremiumWalletScreen(),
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
      _ProfileOption(
        icon: Icons.receipt_long,
        title: 'Order History',
        subtitle: 'View past orders',
        color: PremiumTheme.primaryBlue,
        onTap: () {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const PremiumOrdersScreen(),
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
      _ProfileOption(
        icon: Icons.favorite,
        title: 'Favorites',
        subtitle: 'Your favorite items',
        color: PremiumTheme.errorRed,
        onTap: () {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const PremiumFavoritesScreen(),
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
      _ProfileOption(
        icon: Icons.notifications,
        title: 'Notifications',
        subtitle: 'Manage notifications',
        color: PremiumTheme.warningOrange,
        onTap: () {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const PremiumNotificationsScreen(),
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
      _ProfileOption(
        icon: Icons.help,
        title: 'Help & Support',
        subtitle: 'Get help and support',
        color: PremiumTheme.secondaryBlue,
        onTap: () {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const PremiumHelpSupportScreen(),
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
      _ProfileOption(
        icon: Icons.settings,
        title: 'Settings',
        subtitle: 'App preferences',
        color: PremiumTheme.mediumGrey,
        onTap: () {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const PremiumSettingsScreen(),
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
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Account',
            style: PremiumTheme.titleLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: PremiumTheme.spacingM),
          ...options.asMap().entries.map((entry) {
            final index = entry.key;
            final option = entry.value;
            return _buildProfileOptionCard(option, index);
          }).toList(),
        ],
      ),
    ).animate().fadeIn(
      delay: const Duration(milliseconds: 400),
      duration: PremiumTheme.mediumAnimation,
    );
  }

  Widget _buildProfileOptionCard(_ProfileOption option, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PremiumTheme.spacingM),
      child: PremiumCard(
        onTap: option.onTap,
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: option.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Icon(
                option.icon,
                color: option.color,
                size: 24,
              ),
            ),
            const SizedBox(width: PremiumTheme.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.title,
                    style: PremiumTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    option.subtitle,
                    style: PremiumTheme.bodySmall.copyWith(
                      color: PremiumTheme.mediumGrey,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: PremiumTheme.mediumGrey,
              size: 16,
            ),
          ],
        ),
      ),
    ).animate().fadeIn(
      delay: Duration(milliseconds: 600 + (index * 100)),
      duration: PremiumTheme.mediumAnimation,
    );
  }

  Widget _buildAppInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PremiumTheme.spacingL),
      child: PremiumCard(
        backgroundColor: PremiumTheme.primaryBlue.withOpacity(0.1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: PremiumTheme.primaryBlue,
                  size: 24,
                ),
                const SizedBox(width: PremiumTheme.spacingS),
                Text(
                  'App Information',
                  style: PremiumTheme.titleMedium.copyWith(
                    color: PremiumTheme.primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: PremiumTheme.spacingM),
            
            _buildInfoRow('App Name', AppConstants.appName),
            _buildInfoRow('Version', '1.0.0'),
            _buildInfoRow('University', AppConstants.universityName),
            _buildInfoRow('Institute', AppConstants.instituteName),
            
            const SizedBox(height: PremiumTheme.spacingL),
            
            // Logout Button
            Consumer<AuthProvider>(
              builder: (context, authProvider, child) {
                return PremiumButton(
                  text: 'Logout',
                  type: PremiumButtonType.outline,
                  onPressed: () => _showLogoutDialog(),
                  icon: Icons.logout,
                  textStyle: PremiumTheme.labelMedium.copyWith(
                    color: PremiumTheme.errorRed,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    ).animate().fadeIn(
      delay: const Duration(milliseconds: 1000),
      duration: PremiumTheme.mediumAnimation,
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: PremiumTheme.spacingXS),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: PremiumTheme.bodyMedium.copyWith(
              color: PremiumTheme.primaryBlue.withOpacity(0.8),
            ),
          ),
          Text(
            value,
            style: PremiumTheme.bodyMedium.copyWith(
              color: PremiumTheme.primaryBlue,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: PremiumTheme.errorRed,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _logout() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    authProvider.logout();
    
    // Navigate back to splash screen
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/',
      (route) => false,
    );
  }
}

class _ProfileOption {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  _ProfileOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
}
