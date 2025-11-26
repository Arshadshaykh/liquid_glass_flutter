import 'dart:ui' as ui;
import 'dart:ui';

import 'package:flutter/material.dart';

/// A widget that creates an authentic iOS-style liquid glass effect
/// using fragment shaders for GPU-accelerated rendering with proper
/// reflection, refraction, and optical distortion, especially at edges.
class ShaderGlass extends StatefulWidget {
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

  /// Whether to animate the distortion effect
  final bool animated;

  /// Distortion intensity (0.0 to 1.0, default: 0.5)
  final double distortion;

  /// Reflection intensity (0.0 to 1.0, default: 0.8)
  final double reflection;

  /// Refraction intensity (0.0 to 1.0, default: 0.8) - controls edge refraction
  final double refraction;

  /// Light position (normalized 0-1, default: top-left)
  final Offset lightPosition;

  const ShaderGlass({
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
    this.animated = true,
    this.distortion = 0.5,
    this.reflection = 0.8,
    this.refraction = 0.8,
    this.lightPosition = const Offset(0.2, 0.15),
  });

  @override
  State<ShaderGlass> createState() => _ShaderGlassState();
}

class _ShaderGlassState extends State<ShaderGlass>
    with SingleTickerProviderStateMixin {
  ui.FragmentShader? _shader;
  late AnimationController _animationController;
  bool _shaderLoaded = false;
  bool _shaderLoadError = false;

  @override
  void initState() {
    super.initState();
    _loadShader();

    if (widget.animated) {
      _animationController = AnimationController(
        duration: const Duration(seconds: 10),
        vsync: this,
      )..repeat();
    } else {
      _animationController = AnimationController(
        duration: const Duration(seconds: 1),
        vsync: this,
      );
    }
  }

  Future<void> _loadShader() async {
    try {
      final program = await ui.FragmentProgram.fromAsset(
        'assets/shaders/liquid_glass.frag',
      );
      if (mounted) {
        setState(() {
          _shader = program.fragmentShader();
          _shaderLoaded = true;
        });
      }
    } catch (e) {
      debugPrint('Error loading shader: $e');
      if (mounted) {
        setState(() {
          _shaderLoadError = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _shader?.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final defaultShadows =
        widget.shadows ??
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

    return Container(
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius,
        boxShadow: defaultShadows,
      ),
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        child: Stack(
          children: [
            // Main backdrop blur
            BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: widget.blurIntensity,
                sigmaY: widget.blurIntensity,
              ),
              child: Stack(
                children: [
                  // Base container - this defines the size
                  Container(
                    padding: widget.padding,
                    decoration: BoxDecoration(
                      borderRadius: widget.borderRadius,
                      border: Border.all(
                        color: widget.borderColor,
                        width: widget.borderWidth,
                      ),
                      color:
                          widget.backgroundColor ??
                          Colors.white.withOpacity(0.05),
                    ),
                    child: widget.child,
                  ),
                  // Edge refraction is now handled entirely by the shader for a unified effect
                  // Shader overlay for glass effects
                  if (_shaderLoaded && _shader != null && !_shaderLoadError)
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0.1, // Reduce overall shader overlay opacity
                        child: AnimatedBuilder(
                          animation: _animationController,
                          builder: (context, _) {
                            return CustomPaint(
                              painter: _GlassShaderOverlayPainter(
                                shader: _shader!,
                                opacity: widget.opacity,
                                borderColor: widget.borderColor,
                                borderWidth: widget.borderWidth,
                                backgroundColor:
                                    widget.backgroundColor ??
                                    Colors.white.withOpacity(0.05),
                                blurIntensity: widget.blurIntensity,
                                distortion: widget.distortion,
                                reflection: widget.reflection,
                                refraction: widget.refraction,
                                lightPosition: widget.lightPosition,
                                time: widget.animated
                                    ? _animationController.value * 100
                                    : 0.0,
                              ),
                            );
                          },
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
}

class _GlassShaderOverlayPainter extends CustomPainter {
  final ui.FragmentShader shader;
  final double opacity;
  final Color borderColor;
  final double borderWidth;
  final Color backgroundColor;
  final double blurIntensity;
  final double distortion;
  final double reflection;
  final double refraction;
  final Offset lightPosition;
  final double time;

  _GlassShaderOverlayPainter({
    required this.shader,
    required this.opacity,
    required this.borderColor,
    required this.borderWidth,
    required this.backgroundColor,
    required this.blurIntensity,
    required this.distortion,
    required this.reflection,
    required this.refraction,
    required this.lightPosition,
    required this.time,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Update shader uniforms
    shader.setFloat(0, size.width); // uSize.x
    shader.setFloat(1, size.height); // uSize.y
    shader.setFloat(2, blurIntensity); // uBlurIntensity
    shader.setFloat(3, opacity); // uOpacity
    shader.setFloat(4, time); // uTime
    shader.setFloat(5, borderColor.red / 255.0); // uBorderColor.r
    shader.setFloat(6, borderColor.green / 255.0); // uBorderColor.g
    shader.setFloat(7, borderColor.blue / 255.0); // uBorderColor.b
    shader.setFloat(8, borderColor.alpha / 255.0); // uBorderColor.a
    shader.setFloat(9, borderWidth); // uBorderWidth
    shader.setFloat(10, lightPosition.dx); // uLightPosition.x
    shader.setFloat(11, lightPosition.dy); // uLightPosition.y
    shader.setFloat(12, 0.0); // uLightPosition.z
    shader.setFloat(13, distortion); // uDistortion
    shader.setFloat(14, reflection); // uReflection
    shader.setFloat(15, refraction); // uRefraction
    shader.setFloat(16, backgroundColor.red / 255.0); // uBackgroundColor.r
    shader.setFloat(17, backgroundColor.green / 255.0); // uBackgroundColor.g
    shader.setFloat(18, backgroundColor.blue / 255.0); // uBackgroundColor.b
    shader.setFloat(19, backgroundColor.alpha / 255.0); // uBackgroundColor.a

    // Use screen blend mode for a lighter, more transparent effect
    final paint = Paint()
      ..shader = shader
      ..blendMode = BlendMode.screen;

    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(_GlassShaderOverlayPainter oldDelegate) {
    return oldDelegate.opacity != opacity ||
        oldDelegate.time != time ||
        oldDelegate.distortion != distortion ||
        oldDelegate.reflection != reflection ||
        oldDelegate.refraction != refraction ||
        oldDelegate.lightPosition != lightPosition ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
