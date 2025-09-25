import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/premium_theme.dart';

enum PremiumButtonType {
  primary,
  secondary,
  outline,
  text,
  gradient,
  emerald,
  gold,
}

class PremiumButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final PremiumButtonType type;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;
  final EdgeInsets? padding;
  final double? borderRadius;
  final TextStyle? textStyle;

  const PremiumButton({
    super.key,
    required this.text,
    this.onPressed,
    this.type = PremiumButtonType.primary,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
    this.padding,
    this.borderRadius,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      child: _buildButton(),
    ).animate().scale(
      duration: PremiumTheme.fastAnimation,
      curve: Curves.easeOutBack,
    );
  }

  Widget _buildButton() {
    switch (type) {
      case PremiumButtonType.primary:
        return _buildPrimaryButton();
      case PremiumButtonType.secondary:
        return _buildSecondaryButton();
      case PremiumButtonType.outline:
        return _buildOutlineButton();
      case PremiumButtonType.text:
        return _buildTextButton();
      case PremiumButtonType.gradient:
        return _buildGradientButton();
      case PremiumButtonType.emerald:
        return _buildEmeraldButton();
      case PremiumButtonType.gold:
        return _buildGoldButton();
    }
  }

  Widget _buildPrimaryButton() {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: PremiumTheme.primaryBlue,
        foregroundColor: PremiumTheme.white,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            borderRadius ?? PremiumTheme.radiusMedium,
          ),
        ),
        padding: padding ?? const EdgeInsets.symmetric(
          horizontal: PremiumTheme.spacingL,
          vertical: PremiumTheme.spacingM,
        ),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildSecondaryButton() {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: PremiumTheme.secondaryBlue,
        foregroundColor: PremiumTheme.white,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            borderRadius ?? PremiumTheme.radiusMedium,
          ),
        ),
        padding: padding ?? const EdgeInsets.symmetric(
          horizontal: PremiumTheme.spacingL,
          vertical: PremiumTheme.spacingM,
        ),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildOutlineButton() {
    return OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: PremiumTheme.primaryBlue,
        side: const BorderSide(color: PremiumTheme.primaryBlue, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            borderRadius ?? PremiumTheme.radiusMedium,
          ),
        ),
        padding: padding ?? const EdgeInsets.symmetric(
          horizontal: PremiumTheme.spacingL,
          vertical: PremiumTheme.spacingM,
        ),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildTextButton() {
    return TextButton(
      onPressed: isLoading ? null : onPressed,
      style: TextButton.styleFrom(
        foregroundColor: PremiumTheme.primaryBlue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            borderRadius ?? PremiumTheme.radiusMedium,
          ),
        ),
        padding: padding ?? const EdgeInsets.symmetric(
          horizontal: PremiumTheme.spacingM,
          vertical: PremiumTheme.spacingS,
        ),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildGradientButton() {
    return Container(
      decoration: BoxDecoration(
        gradient: PremiumTheme.primaryGradient,
        borderRadius: BorderRadius.circular(
          borderRadius ?? PremiumTheme.radiusMedium,
        ),
        boxShadow: PremiumTheme.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(
            borderRadius ?? PremiumTheme.radiusMedium,
          ),
          child: Container(
            padding: padding ?? const EdgeInsets.symmetric(
              horizontal: PremiumTheme.spacingL,
              vertical: PremiumTheme.spacingM,
            ),
            child: _buildButtonContent(),
          ),
        ),
      ),
    );
  }

  Widget _buildEmeraldButton() {
    return Container(
      decoration: BoxDecoration(
        gradient: PremiumTheme.emeraldGradient,
        borderRadius: BorderRadius.circular(
          borderRadius ?? PremiumTheme.radiusMedium,
        ),
        boxShadow: PremiumTheme.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(
            borderRadius ?? PremiumTheme.radiusMedium,
          ),
          child: Container(
            padding: padding ?? const EdgeInsets.symmetric(
              horizontal: PremiumTheme.spacingL,
              vertical: PremiumTheme.spacingM,
            ),
            child: _buildButtonContent(),
          ),
        ),
      ),
    );
  }

  Widget _buildGoldButton() {
    return Container(
      decoration: BoxDecoration(
        gradient: PremiumTheme.goldGradient,
        borderRadius: BorderRadius.circular(
          borderRadius ?? PremiumTheme.radiusMedium,
        ),
        boxShadow: PremiumTheme.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(
            borderRadius ?? PremiumTheme.radiusMedium,
          ),
          child: Container(
            padding: padding ?? const EdgeInsets.symmetric(
              horizontal: PremiumTheme.spacingL,
              vertical: PremiumTheme.spacingM,
            ),
            child: _buildButtonContent(),
          ),
        ),
      ),
    );
  }

  Widget _buildButtonContent() {
    if (isLoading) {
      return const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(PremiumTheme.white),
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: PremiumTheme.spacingS),
          Text(
            text,
            style: textStyle ?? PremiumTheme.labelLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    return Text(
      text,
      style: textStyle ?? PremiumTheme.labelLarge.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );
  }
}


// Premium Icon Button
class PremiumIconButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final IconData icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? size;
  final EdgeInsets? padding;

  const PremiumIconButton({
    super.key,
    this.onPressed,
    required this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.size,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? PremiumTheme.lightGrey,
        borderRadius: BorderRadius.circular(PremiumTheme.radiusMedium),
        boxShadow: PremiumTheme.cardShadow,
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(
          icon,
          color: foregroundColor ?? PremiumTheme.darkGrey,
          size: size ?? 24,
        ),
        padding: padding ?? const EdgeInsets.all(PremiumTheme.spacingM),
      ),
    ).animate().scale(
      duration: PremiumTheme.fastAnimation,
      curve: Curves.easeOutBack,
    );
  }
}
