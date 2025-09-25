import 'package:flutter/material.dart';
import '../../theme/premium_theme.dart';
import '../../widgets/premium/premium_card.dart';

class PremiumNotificationsScreen extends StatefulWidget {
  const PremiumNotificationsScreen({super.key});

  @override
  State<PremiumNotificationsScreen> createState() => _PremiumNotificationsScreenState();
}

class _PremiumNotificationsScreenState extends State<PremiumNotificationsScreen> {
  bool _orderNotifications = true;
  bool _promotionNotifications = true;
  bool _walletNotifications = true;
  bool _systemNotifications = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumTheme.lightGrey,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: PremiumTheme.primaryBlue,
        foregroundColor: PremiumTheme.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _saveSettings,
            child: Text(
              'Save',
              style: PremiumTheme.bodyMedium.copyWith(
                color: PremiumTheme.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(PremiumTheme.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Notification Settings
            _buildNotificationSection(
              title: 'Order Notifications',
              subtitle: 'Get notified about your order status',
              value: _orderNotifications,
              onChanged: (value) => setState(() => _orderNotifications = value),
            ),
            
            const SizedBox(height: PremiumTheme.spacingM),
            
            _buildNotificationSection(
              title: 'Promotion Notifications',
              subtitle: 'Receive offers and discounts',
              value: _promotionNotifications,
              onChanged: (value) => setState(() => _promotionNotifications = value),
            ),
            
            const SizedBox(height: PremiumTheme.spacingM),
            
            _buildNotificationSection(
              title: 'Wallet Notifications',
              subtitle: 'Get notified about wallet transactions',
              value: _walletNotifications,
              onChanged: (value) => setState(() => _walletNotifications = value),
            ),
            
            const SizedBox(height: PremiumTheme.spacingM),
            
            _buildNotificationSection(
              title: 'System Notifications',
              subtitle: 'App updates and maintenance alerts',
              value: _systemNotifications,
              onChanged: (value) => setState(() => _systemNotifications = value),
            ),
            
            const SizedBox(height: PremiumTheme.spacingXL),
            
            // Recent Notifications
            _buildRecentNotifications(),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationSection({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return PremiumCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: PremiumTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: PremiumTheme.bodySmall.copyWith(
                    color: PremiumTheme.mediumGrey,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: PremiumTheme.primaryBlue,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentNotifications() {
    final notifications = [
      {
        'title': 'Order Delivered',
        'message': 'Your order from Campus Cafe has been delivered',
        'time': '2 hours ago',
        'type': 'order',
      },
      {
        'title': 'Wallet Top-up',
        'message': '₹50.00 has been added to your wallet',
        'time': '1 day ago',
        'type': 'wallet',
      },
      {
        'title': 'Special Offer',
        'message': '20% off on all pizzas at Pizza Corner',
        'time': '2 days ago',
        'type': 'promotion',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Notifications',
          style: PremiumTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: PremiumTheme.spacingM),
        ...notifications.map((notification) => _buildNotificationCard(notification)).toList(),
      ],
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    Color iconColor;
    IconData icon;
    
    switch (notification['type']) {
      case 'order':
        iconColor = PremiumTheme.successGreen;
        icon = Icons.delivery_dining;
        break;
      case 'wallet':
        iconColor = PremiumTheme.primaryBlue;
        icon = Icons.account_balance_wallet;
        break;
      case 'promotion':
        iconColor = PremiumTheme.warningOrange;
        icon = Icons.local_offer;
        break;
      default:
        iconColor = PremiumTheme.mediumGrey;
        icon = Icons.notifications;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: PremiumTheme.spacingM),
      child: PremiumCard(
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 24,
              ),
            ),
            const SizedBox(width: PremiumTheme.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification['title'],
                    style: PremiumTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification['message'],
                    style: PremiumTheme.bodySmall.copyWith(
                      color: PremiumTheme.mediumGrey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification['time'],
                    style: PremiumTheme.labelSmall.copyWith(
                      color: PremiumTheme.mediumGrey,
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

  void _saveSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notification settings saved!'),
        backgroundColor: PremiumTheme.successGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
