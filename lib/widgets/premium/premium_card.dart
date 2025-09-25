import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/premium_theme.dart';

class PremiumCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color? backgroundColor;
  final double? borderRadius;
  final List<BoxShadow>? boxShadow;
  final VoidCallback? onTap;
  final bool isAnimated;

  const PremiumCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.borderRadius,
    this.boxShadow,
    this.onTap,
    this.isAnimated = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget card = Container(
      margin: margin,
      padding: padding ?? const EdgeInsets.all(PremiumTheme.spacingM),
      decoration: BoxDecoration(
        color: backgroundColor ?? PremiumTheme.white,
        borderRadius: BorderRadius.circular(
          borderRadius ?? PremiumTheme.radiusLarge,
        ),
        boxShadow: boxShadow ?? PremiumTheme.cardShadow,
      ),
      child: child,
    );

    if (onTap != null) {
      card = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(
            borderRadius ?? PremiumTheme.radiusLarge,
          ),
          child: card,
        ),
      );
    }

    if (isAnimated) {
      return card.animate().fadeIn(
        duration: PremiumTheme.mediumAnimation,
        curve: Curves.easeOutCubic,
      ).slideY(
        begin: 0.1,
        end: 0,
        duration: PremiumTheme.mediumAnimation,
        curve: Curves.easeOutCubic,
      );
    }

    return card;
  }
}

class PremiumGradientCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Gradient gradient;
  final double? borderRadius;
  final List<BoxShadow>? boxShadow;
  final VoidCallback? onTap;
  final bool isAnimated;

  const PremiumGradientCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    required this.gradient,
    this.borderRadius,
    this.boxShadow,
    this.onTap,
    this.isAnimated = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget card = Container(
      margin: margin,
      padding: padding ?? const EdgeInsets.all(PremiumTheme.spacingM),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(
          borderRadius ?? PremiumTheme.radiusLarge,
        ),
        boxShadow: boxShadow ?? PremiumTheme.cardShadow,
      ),
      child: child,
    );

    if (onTap != null) {
      card = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(
            borderRadius ?? PremiumTheme.radiusLarge,
          ),
          child: card,
        ),
      );
    }

    if (isAnimated) {
      return card.animate().fadeIn(
        duration: PremiumTheme.mediumAnimation,
        curve: Curves.easeOutCubic,
      ).slideY(
        begin: 0.1,
        end: 0,
        duration: PremiumTheme.mediumAnimation,
        curve: Curves.easeOutCubic,
      );
    }

    return card;
  }
}

class PremiumVendorCard extends StatelessWidget {
  final String name;
  final String description;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final bool isOpen;
  final String discount;
  final VoidCallback? onTap;

  const PremiumVendorCard({
    super.key,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.isOpen,
    required this.discount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: SizedBox(
        height: 280, // Fixed height to prevent overflow
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with discount badge
            Stack(
              children: [
                Container(
                  height: 160,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(PremiumTheme.radiusLarge),
                      topRight: Radius.circular(PremiumTheme.radiusLarge),
                    ),
                    image: DecorationImage(
                      image: NetworkImage(imageUrl),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                // Discount Badge
                Positioned(
                  top: PremiumTheme.spacingM,
                  left: PremiumTheme.spacingM,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: PremiumTheme.spacingS,
                      vertical: PremiumTheme.spacingXS,
                    ),
                    decoration: BoxDecoration(
                      gradient: PremiumTheme.emeraldGradient,
                      borderRadius: BorderRadius.circular(PremiumTheme.radiusSmall),
                    ),
                    child: Text(
                      discount,
                      style: PremiumTheme.labelSmall.copyWith(
                        color: PremiumTheme.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                // Status Badge
                Positioned(
                  top: PremiumTheme.spacingM,
                  right: PremiumTheme.spacingM,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: PremiumTheme.spacingS,
                      vertical: PremiumTheme.spacingXS,
                    ),
                    decoration: BoxDecoration(
                      color: isOpen ? PremiumTheme.successGreen : PremiumTheme.errorRed,
                      borderRadius: BorderRadius.circular(PremiumTheme.radiusSmall),
                    ),
                    child: Text(
                      isOpen ? 'Open' : 'Closed',
                      style: PremiumTheme.labelSmall.copyWith(
                        color: PremiumTheme.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(PremiumTheme.spacingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name
                    Text(
                      name,
                      style: PremiumTheme.titleLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    const SizedBox(height: PremiumTheme.spacingXS),
                    
                    // Description
                    Text(
                      description,
                      style: PremiumTheme.bodyMedium.copyWith(
                        color: PremiumTheme.mediumGrey,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    const SizedBox(height: PremiumTheme.spacingM),
                    
                    // Rating and Reviews
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: PremiumTheme.spacingS,
                            vertical: PremiumTheme.spacingXS,
                          ),
                          decoration: BoxDecoration(
                            color: PremiumTheme.warningOrange.withOpacity(0.1),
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
                              const SizedBox(width: 2),
                              Text(
                                rating.toString(),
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
                          '($reviewCount reviews)',
                          style: PremiumTheme.bodySmall.copyWith(
                            color: PremiumTheme.mediumGrey,
                          ),
                        ),
                      ],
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
}

class PremiumWalletCard extends StatelessWidget {
  final double balance;
  final VoidCallback? onTopUp;

  const PremiumWalletCard({
    super.key,
    required this.balance,
    this.onTopUp,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumGradientCard(
      gradient: PremiumTheme.primaryGradient,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Wallet Balance',
                    style: PremiumTheme.bodyMedium.copyWith(
                      color: PremiumTheme.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: PremiumTheme.spacingXS),
                  Text(
                    '₹${balance.toStringAsFixed(2)}',
                    style: PremiumTheme.displayMedium.copyWith(
                      color: PremiumTheme.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              Icon(
                Icons.account_balance_wallet,
                color: PremiumTheme.white,
                size: 32,
              ),
            ],
          ),
          
          const SizedBox(height: PremiumTheme.spacingL),
          
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onTopUp,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: PremiumTheme.primaryBlue,
                side: BorderSide(color: PremiumTheme.primaryBlue),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
                ),
                padding: const EdgeInsets.symmetric(vertical: PremiumTheme.spacingM),
              ),
              child: Text(
                'Top Up',
                style: PremiumTheme.labelMedium.copyWith(
                  color: PremiumTheme.primaryBlue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PremiumOrderCard extends StatelessWidget {
  final String orderId;
  final String vendorName;
  final double totalAmount;
  final String status;
  final DateTime orderDate;
  final VoidCallback? onTap;

  const PremiumOrderCard({
    super.key,
    required this.orderId,
    required this.vendorName,
    required this.totalAmount,
    required this.status,
    required this.orderDate,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order #$orderId',
                style: PremiumTheme.titleMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: PremiumTheme.spacingS,
                  vertical: PremiumTheme.spacingXS,
                ),
                decoration: BoxDecoration(
                  color: _getStatusColor(status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(PremiumTheme.radiusSmall),
                ),
                child: Text(
                  status,
                  style: PremiumTheme.labelSmall.copyWith(
                    color: _getStatusColor(status),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: PremiumTheme.spacingS),
          
          Text(
            vendorName,
            style: PremiumTheme.bodyMedium.copyWith(
              color: PremiumTheme.mediumGrey,
            ),
          ),
          
          const SizedBox(height: PremiumTheme.spacingS),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₹${totalAmount.toStringAsFixed(2)}',
                style: PremiumTheme.titleLarge.copyWith(
                  color: PremiumTheme.primaryBlue,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                _formatDate(orderDate),
                style: PremiumTheme.bodySmall.copyWith(
                  color: PremiumTheme.mediumGrey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'placed':
        return PremiumTheme.warningOrange;
      case 'accepted':
        return PremiumTheme.primaryBlue;
      case 'preparing':
        return PremiumTheme.secondaryBlue;
      case 'ready':
        return PremiumTheme.emeraldGreen;
      case 'completed':
        return PremiumTheme.successGreen;
      default:
        return PremiumTheme.mediumGrey;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
