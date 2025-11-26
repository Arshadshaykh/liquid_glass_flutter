import 'package:flutter/material.dart';
import 'liquid_glass.dart';

/// A card widget with authentic iOS-style liquid glass effect
class LiquidGlassCard extends StatelessWidget {
  /// The child widget to display inside the card
  final Widget child;

  /// Card width (null for auto)
  final double? width;

  /// Card height (null for auto)
  final double? height;

  /// Blur intensity
  final double blurIntensity;

  /// Opacity of the glass
  final double opacity;

  /// Border radius
  final BorderRadius borderRadius;

  /// Background color tint
  final Color? backgroundColor;

  /// Padding inside the card
  final EdgeInsetsGeometry padding;

  /// Margin around the card
  final EdgeInsetsGeometry? margin;

  /// Click callback (makes card tappable)
  final VoidCallback? onTap;

  const LiquidGlassCard({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.blurIntensity = 20.0,
    this.opacity = 0.15,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.backgroundColor,
    this.padding = const EdgeInsets.all(20),
    this.margin,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = LiquidGlass(
      blurIntensity: blurIntensity,
      opacity: opacity,
      borderRadius: borderRadius,
      backgroundColor: backgroundColor,
      padding: padding,
      child: SizedBox(
        width: width,
        height: height,
        child: child,
      ),
    );

    Widget wrappedCard = margin != null
        ? Container(
            margin: margin,
            child: card,
          )
        : card;

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: wrappedCard,
      );
    }

    return wrappedCard;
  }
}

