import 'dart:ui' as ui;
import 'dart:ui';
import 'package:flutter/material.dart';

/// A widget that captures the background and applies a complete liquid glass effect
/// with shader-based distortion, refraction, and reflection - similar to iOS liquid glass.
/// 
/// This widget captures the background behind it and renders it clearly in the center,
/// with optical effects (distortion, refraction, reflection) only at edges and curves.
class LiquidGlassRenderer extends StatefulWidget {
  /// The child widget to display inside the glass
  final Widget child;

  /// Blur intensity for edges only (default: 25.0)
  final double blurIntensity;

  /// Opacity of the glass overlay at edges (0.0 to 1.0, default: 0.15)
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

  /// Distortion intensity (0.0 to 1.0, default: 0.7) - controls edge warping
  final double distortion;

  /// Reflection intensity (0.0 to 1.0, default: 0.9)
  final double reflection;

  /// Refraction intensity (0.0 to 1.0, default: 0.9) - controls edge refraction
  final double refraction;

  /// Light position (normalized 0-1, default: top-left)
  final Offset lightPosition;

  /// Width of the glass element (null for auto)
  final double? width;

  /// Height of the glass element (null for auto)
  final double? height;

  /// Edge effect width - how far from edges the effects extend (0.0 to 0.5, default: 0.15)
  final double edgeWidth;

  const LiquidGlassRenderer({
    super.key,
    required this.child,
    this.blurIntensity = 25.0,
    this.opacity = 0.15,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.borderWidth = 1.5,
    this.borderColor = const Color(0x40FFFFFF),
    this.backgroundColor,
    this.shadows,
    this.padding,
    this.animated = true,
    this.distortion = 0.7,
    this.reflection = 0.9,
    this.refraction = 0.9,
    this.lightPosition = const Offset(0.2, 0.15),
    this.width,
    this.height,
    this.edgeWidth = 0.15,
  });

  @override
  State<LiquidGlassRenderer> createState() => _LiquidGlassRendererState();
}

class _LiquidGlassRendererState extends State<LiquidGlassRenderer>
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
        'assets/shaders/liquid_glass_edge_only.frag',
      );
      if (mounted) {
        setState(() {
          _shader = program.fragmentShader();
          _shaderLoaded = true;
        });
      }
    } catch (e) {
      debugPrint('Error loading edge-only shader: $e');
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
    final defaultShadows = widget.shadows ??
        [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 40,
            offset: const Offset(0, 15),
            spreadRadius: -8,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 80,
            offset: const Offset(0, 8),
            spreadRadius: -15,
          ),
        ];

    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius,
        boxShadow: defaultShadows,
      ),
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        child: Stack(
          children: [
            // Clear background capture - minimal blur so background is clearly visible
            BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: widget.blurIntensity * 0.15, // Very minimal blur for clarity
                sigmaY: widget.blurIntensity * 0.15,
              ),
              child: Container(
                width: widget.width,
                height: widget.height,
                padding: widget.padding,
                decoration: BoxDecoration(
                  borderRadius: widget.borderRadius,
                  border: Border.all(
                    color: widget.borderColor,
                    width: widget.borderWidth,
                  ),
                  // Nearly transparent center - background shows through clearly
                  color: widget.backgroundColor ?? Colors.white.withOpacity(0.005),
                ),
                child: widget.child,
              ),
            ),
            // Edge-only blur overlay - creates blur only at curved edges
            _buildEdgeBlurOverlay(),
            // Shader overlay for edge-only glass effects
            if (_shaderLoaded && _shader != null && !_shaderLoadError)
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _LiquidGlassRendererPainter(
                        shader: _shader!,
                        opacity: widget.opacity,
                        borderColor: widget.borderColor,
                        borderWidth: widget.borderWidth,
                        backgroundColor:
                            widget.backgroundColor ?? Colors.white.withOpacity(0.005),
                        blurIntensity: widget.blurIntensity,
                        distortion: widget.distortion,
                        reflection: widget.reflection,
                        refraction: widget.refraction,
                        lightPosition: widget.lightPosition,
                        time: widget.animated
                            ? _animationController.value * 100
                            : 0.0,
                        edgeWidth: widget.edgeWidth,
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEdgeBlurOverlay() {
    // Create edge-only blur using BackdropFilter with gradient mask
    return Positioned.fill(
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: widget.blurIntensity,
            sigmaY: widget.blurIntensity,
          ),
          child: CustomPaint(
            painter: _EdgeBlurMaskPainter(
              borderRadius: widget.borderRadius,
              edgeWidth: widget.edgeWidth,
            ),
          ),
        ),
      ),
    );
  }
}

/// Painter that creates a mask for edge-only blur effect
class _EdgeBlurMaskPainter extends CustomPainter {
  final BorderRadius borderRadius;
  final double edgeWidth;

  _EdgeBlurMaskPainter({
    required this.borderRadius,
    required this.edgeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Create a gradient mask: transparent in center, opaque at edges
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = (size.width + size.height) / 4;
    
    // Create mask: 0 at center, 1 at edges
    final paint = Paint()
      ..shader = ui.Gradient.radial(
        center,
        maxRadius * (1.0 - edgeWidth),
        [
          Colors.transparent,
          Colors.transparent,
          Colors.white.withOpacity(0.0),
          Colors.white.withOpacity(0.4),
        ],
        [0.0, 0.5, 1.0 - edgeWidth, 1.0],
        TileMode.clamp,
      )
      ..blendMode = BlendMode.dstIn;

    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(_EdgeBlurMaskPainter oldDelegate) {
    return oldDelegate.edgeWidth != edgeWidth;
  }
}

class _LiquidGlassRendererPainter extends CustomPainter {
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
  final double edgeWidth;

  _LiquidGlassRendererPainter({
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
    required this.edgeWidth,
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
    shader.setFloat(20, edgeWidth); // uEdgeWidth

    // Use overlay blend mode for edge effects
    final paint = Paint()
      ..shader = shader
      ..blendMode = BlendMode.overlay;

    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(_LiquidGlassRendererPainter oldDelegate) {
    return oldDelegate.opacity != opacity ||
        oldDelegate.time != time ||
        oldDelegate.distortion != distortion ||
        oldDelegate.reflection != reflection ||
        oldDelegate.refraction != refraction ||
        oldDelegate.lightPosition != lightPosition ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.edgeWidth != edgeWidth;
  }
}
