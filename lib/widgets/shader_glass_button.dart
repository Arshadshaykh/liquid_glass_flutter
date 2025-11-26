import 'package:flutter/material.dart';

import 'liquid_glass_button.dart';
import 'shader_glass.dart';

/// A button widget with shader-based authentic iOS-style liquid glass effect
class ShaderGlassButton extends StatelessWidget {
  /// Button text
  final String text;

  /// Callback when button is pressed
  final VoidCallback? onPressed;

  /// Button width (null for auto)
  final double? width;

  /// Button height (default: 56.0)
  final double height;

  /// Text style
  final TextStyle? textStyle;

  /// Icon to display before text
  final IconData? icon;

  /// Icon position relative to text
  final IconPosition iconPosition;

  /// Blur intensity
  final double blurIntensity;

  /// Opacity of the glass
  final double opacity;

  /// Border radius
  final BorderRadius borderRadius;

  /// Background color tint
  final Color? backgroundColor;

  /// Text color
  final Color? textColor;

  /// Disabled state opacity
  final double disabledOpacity;

  /// Distortion intensity
  final double distortion;

  /// Reflection intensity
  final double reflection;

  /// Whether to animate
  final bool animated;

  const ShaderGlassButton({
    super.key,
    required this.text,
    this.onPressed,
    this.width,
    this.height = 56.0,
    this.textStyle,
    this.icon,
    this.iconPosition = IconPosition.left,
    this.blurIntensity = 20.0,
    this.opacity = 0.15,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.backgroundColor,
    this.textColor,
    this.disabledOpacity = 0.5,
    this.distortion = 0.5,
    this.reflection = 0.8,
    this.animated = true,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;
    final effectiveTextColor =
        textColor ?? (isEnabled ? Colors.white : Colors.white.withOpacity(0.6));

    Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null && iconPosition == IconPosition.left)
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Icon(icon, color: effectiveTextColor, size: 20),
          ),
        Flexible(
          child: Text(
            text,
            style:
                (textStyle ??
                        const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ))
                    .copyWith(color: effectiveTextColor),
            textAlign: TextAlign.center,
          ),
        ),
        if (icon != null && iconPosition == IconPosition.right)
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Icon(icon, color: effectiveTextColor, size: 20),
          ),
      ],
    );

    return Opacity(
      opacity: isEnabled ? 1.0 : disabledOpacity,
      child: GestureDetector(
        onTap: isEnabled ? onPressed : null,
        child: ShaderGlass(
          blurIntensity: blurIntensity,
          opacity: opacity,
          borderRadius: borderRadius,
          backgroundColor: backgroundColor,
          distortion: distortion,
          reflection: reflection,
          animated: animated,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: SizedBox(
            width: width,
            height: height,
            child: Center(child: content),
          ),
        ),
      ),
    );
  }
}
