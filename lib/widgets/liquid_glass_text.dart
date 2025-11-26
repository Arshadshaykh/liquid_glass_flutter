import 'package:flutter/material.dart';
import 'liquid_glass.dart';

/// A text widget with authentic iOS-style liquid glass effect background
class LiquidGlassText extends StatelessWidget {
  /// The text to display
  final String text;

  /// Text style
  final TextStyle? style;

  /// Text alignment
  final TextAlign? textAlign;

  /// Maximum number of lines
  final int? maxLines;

  /// How to handle text overflow
  final TextOverflow? overflow;

  /// Blur intensity
  final double blurIntensity;

  /// Opacity of the glass
  final double opacity;

  /// Border radius
  final BorderRadius borderRadius;

  /// Background color tint
  final Color? backgroundColor;

  /// Padding around the text
  final EdgeInsetsGeometry padding;

  const LiquidGlassText({
    super.key,
    required this.text,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.blurIntensity = 20.0,
    this.opacity = 0.15,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.backgroundColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  });

  @override
  Widget build(BuildContext context) {
    return LiquidGlass(
      blurIntensity: blurIntensity,
      opacity: opacity,
      borderRadius: borderRadius,
      backgroundColor: backgroundColor,
      padding: padding,
      child: Text(
        text,
        style: style ??
            TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              shadows: [
                Shadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow ?? TextOverflow.visible,
      ),
    );
  }
}

