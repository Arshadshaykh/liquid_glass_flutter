import 'dart:ui';

import 'package:flutter/material.dart';

/// A widget that creates an authentic iOS-style liquid glass effect
/// with proper reflection, refraction, and optical distortion.
class LiquidGlass extends StatelessWidget {
  /// The child widget to wrap with the glass effect
  final Widget child;

  /// Blur intensity for the backdrop filter (default: 20.0)
  final double blurIntensity;

  /// Opacity of the glass overlay (0.0 to 1.0, default: 0.15)
  final double opacity;

  /// Border radius for rounded corners
  final BorderRadius borderRadius;

  /// Border width (default: 1.5)
  final double borderWidth;

  /// Border color (default: white with low opacity)
  final Color borderColor;

  /// Background tint color
  final Color? backgroundColor;

  /// Box shadow for depth
  final List<BoxShadow>? shadows;

  /// Padding around the child
  final EdgeInsetsGeometry? padding;

  /// Whether to show the top reflection highlight
  final bool showReflection;

  /// Custom gradient overlay for enhanced glass effect
  final Gradient? gradientOverlay;

  const LiquidGlass({
    super.key,
    required this.child,
    this.blurIntensity = 20.0,
    this.opacity = 0.15,
    this.borderRadius = BorderRadius.zero,
    this.borderWidth = 1.5,
    this.borderColor = const Color(0x40FFFFFF),
    this.backgroundColor,
    this.shadows,
    this.padding,
    this.showReflection = true,
    this.gradientOverlay,
  });

  @override
  Widget build(BuildContext context) {
    final defaultShadows =
        shadows ??
        [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 30,
            offset: const Offset(0, 10),
            spreadRadius: -5,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 60,
            offset: const Offset(0, 5),
            spreadRadius: -10,
          ),
        ];

    final defaultGradient =
        gradientOverlay ??
        LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(opacity * 1.2),
            Colors.white.withOpacity(opacity * 0.8),
            Colors.white.withOpacity(opacity * 0.4),
            Colors.white.withOpacity(opacity * 0.6),
          ],
          stops: const [0.0, 0.3, 0.7, 1.0],
        );

    return ClipRRect(
      borderRadius: borderRadius,
      child: Stack(
        children: [
          // Shadow layer
          Container(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              boxShadow: defaultShadows,
            ),
          ),
          // Main glass effect
          BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: blurIntensity,
              sigmaY: blurIntensity,
            ),
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                border: Border.all(color: borderColor, width: borderWidth),
                gradient: defaultGradient,
                color: backgroundColor ?? Colors.white.withOpacity(0.05),
              ),
              child: Stack(
                children: [
                  // Main content
                  child,
                  // Top reflection highlight (primary light source)
                  if (showReflection)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          borderRadius: borderRadius.copyWith(
                            bottomLeft: Radius.zero,
                            bottomRight: Radius.zero,
                          ),
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.6),
                              Colors.white.withOpacity(0.3),
                              Colors.white.withOpacity(0.0),
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                  // Secondary reflection from top-left (refraction effect)
                  if (showReflection)
                    Positioned(
                      top: 0,
                      left: 0,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          borderRadius: borderRadius.copyWith(
                            bottomRight: Radius.zero,
                            topRight: Radius.zero,
                            bottomLeft: Radius.zero,
                          ),
                          gradient: RadialGradient(
                            center: Alignment.topLeft,
                            radius: 1.0,
                            colors: [
                              Colors.white.withOpacity(0.3),
                              Colors.white.withOpacity(0.1),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.3, 1.0],
                          ),
                        ),
                      ),
                    ),
                  // Bottom inner shadow for depth
                  if (showReflection)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          borderRadius: borderRadius.copyWith(
                            topLeft: Radius.zero,
                            topRight: Radius.zero,
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.15),
                              Colors.black.withOpacity(0.25),
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                  // Side edge highlights for 3D effect
                  if (showReflection)
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: 1,
                        decoration: BoxDecoration(
                          borderRadius: borderRadius.copyWith(
                            topRight: Radius.zero,
                            bottomRight: Radius.zero,
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withOpacity(0.2),
                              Colors.white.withOpacity(0.1),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
