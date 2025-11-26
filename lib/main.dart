import 'package:flutter/material.dart';

import 'widgets/widgets.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Liquid Glass Effect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const LiquidGlassDemo(),
    );
  }
}

class LiquidGlassDemo extends StatefulWidget {
  const LiquidGlassDemo({super.key});

  @override
  State<LiquidGlassDemo> createState() => _LiquidGlassDemoState();
}

class _LiquidGlassDemoState extends State<LiquidGlassDemo>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int _counter = 0;

  // Draggable button position
  Offset _draggableButtonPosition = const Offset(100, 200);

  // Draggable renderer position
  Offset _draggableRendererPosition = const Offset(250, 300);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(
      begin: -50,
      end: 50,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // Main content
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.purple.shade900,
                  Colors.blue.shade900,
                  Colors.indigo.shade900,
                  Colors.purple.shade800,
                ],
                stops: const [0.0, 0.3, 0.7, 1.0],
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Title
                    LiquidGlassText(
                      text: 'Liquid Glass Effect',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                      padding: const EdgeInsets.all(20),
                      borderRadius: const BorderRadius.all(Radius.circular(20)),
                    ),
                    const SizedBox(height: 24),

                    // Animated floating orb background
                    AnimatedBuilder(
                      animation: _animation,
                      builder: (context, child) {
                        return Stack(
                          children: [
                            Positioned(
                              left: _animation.value + 100,
                              top: 100,
                              child: Container(
                                width: 200,
                                height: 200,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      Colors.pink.withOpacity(0.6),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: -_animation.value + 100,
                              bottom: 100,
                              child: Container(
                                width: 250,
                                height: 250,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      Colors.cyan.withOpacity(0.5),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: -_animation.value + 100,
                              bottom: 200,
                              child: Container(
                                width: 250,
                                height: 250,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      Colors.cyan.withOpacity(0.5),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // Content
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Buttons Section
                                _buildSection('Buttons', [
                                  LiquidGlassButton(
                                    text: 'Primary Button',
                                    onPressed: () {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Primary button tapped!',
                                          ),
                                          backgroundColor: Colors.black54,
                                        ),
                                      );
                                    },
                                    icon: Icons.star,
                                  ),
                                  const SizedBox(height: 16),
                                  LiquidGlassButton(
                                    text: 'Secondary Button',
                                    onPressed: () {},
                                    backgroundColor: Colors.white.withOpacity(
                                      0.1,
                                    ),
                                    blurIntensity: 25.0,
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(12),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  LiquidGlassButton(
                                    text: 'Disabled Button',
                                    onPressed: null,
                                  ),
                                  const SizedBox(height: 16),
                                  LiquidGlassButton(
                                    text: 'Icon Right',
                                    onPressed: () {},
                                    icon: Icons.arrow_forward,
                                    iconPosition: IconPosition.right,
                                    width: 200,
                                  ),
                                ]),
                                const SizedBox(height: 32),

                                // Cards Section
                                _buildSection('Cards', [
                                  LiquidGlassCard(
                                    onTap: () {
                                      setState(() => _counter++);
                                    },
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                color: Colors.white.withOpacity(
                                                  0.2,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: const Icon(
                                                Icons.dashboard,
                                                color: Colors.white,
                                                size: 24,
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            const Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Interactive Card',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  SizedBox(height: 4),
                                                  Text(
                                                    'Tap to increment counter',
                                                    style: TextStyle(
                                                      color: Colors.white70,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        LiquidGlassText(
                                          text: 'Counter: $_counter',
                                          style: const TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          padding: const EdgeInsets.all(16),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  LiquidGlassCard(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Custom Glass Card',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          'This card demonstrates the liquid glass effect with proper reflection, refraction, and optical distortion. The backdrop blur creates a stunning depth effect.',
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(
                                              0.9,
                                            ),
                                            fontSize: 14,
                                            height: 1.5,
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: [
                                            _buildChip('Flutter'),
                                            _buildChip('iOS Style'),
                                            _buildChip('Glass Effect'),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ]),
                                const SizedBox(height: 32),

                                // Text Section
                                _buildSection('Text Components', [
                                  LiquidGlassText(
                                    text: 'Simple Glass Text',
                                    padding: const EdgeInsets.all(16),
                                  ),
                                  const SizedBox(height: 12),
                                  LiquidGlassText(
                                    text:
                                        'Custom Styled Text with Longer Content',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    padding: const EdgeInsets.all(16),
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(16),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  LiquidGlassText(
                                    text:
                                        'This is a longer text example that demonstrates how the liquid glass effect works with multi-line content. The effect should be consistent across all lines.',
                                    padding: const EdgeInsets.all(16),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ]),
                                const SizedBox(height: 32),

                                // Custom Glass Examples
                                _buildSection('Custom Variations', [
                                  LiquidGlass(
                                    blurIntensity: 30.0,
                                    opacity: 0.2,
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(20),
                                    ),
                                    padding: const EdgeInsets.all(20),
                                    backgroundColor: Colors.white.withOpacity(
                                      0.1,
                                    ),
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: [
                                        Column(
                                          children: [
                                            Icon(
                                              Icons.favorite,
                                              color: Colors.white,
                                              size: 32,
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                              'Like',
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Column(
                                          children: [
                                            Icon(
                                              Icons.share,
                                              color: Colors.white,
                                              size: 32,
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                              'Share',
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Column(
                                          children: [
                                            Icon(
                                              Icons.bookmark,
                                              color: Colors.white,
                                              size: 32,
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                              'Save',
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ]),
                                const SizedBox(height: 32),

                                // Shader-Based Glass Effects
                                _buildSection('Shader-Based Glass Effects', [
                                  const Text(
                                    'GPU-accelerated glass effects with advanced shaders:',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  ShaderGlassButton(
                                    text: 'Shader Glass Button',
                                    onPressed: () {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Shader button tapped!',
                                          ),
                                          backgroundColor: Colors.black54,
                                        ),
                                      );
                                    },
                                    icon: Icons.auto_awesome,
                                    distortion: 0.9,
                                    reflection: 0.9,
                                    blurIntensity: 0,
                                    animated: true,
                                  ),
                                  const SizedBox(height: 16),
                                  ShaderGlassButton(
                                    text: 'High Distortion',
                                    onPressed: () {},
                                    distortion: 1.0,
                                    reflection: 0.3,
                                    blurIntensity: 25.0,
                                  ),
                                  const SizedBox(height: 16),
                                  ShaderGlassButton(
                                    text: 'Subtle Effect',
                                    onPressed: () {},
                                    distortion: 0.9,
                                    reflection: 0.9,
                                    blurIntensity: 0,
                                    animated: false,
                                  ),
                                  const SizedBox(height: 24),
                                  const Text(
                                    'Shader glass uses fragment shaders (.frag files) for authentic reflection, refraction, and optical distortion effects.',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ]),
                                const SizedBox(height: 32),

                                // Background Capture Glass Renderer
                                _buildSection('Background Capture Glass', [
                                  const Text(
                                    'Captures background and applies complete liquid glass effect:',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  LiquidGlassRenderer(
                                    width: double.infinity,
                                    height: 200,
                                    blurIntensity: 0,
                                    distortion: 0,
                                    reflection: 0,
                                    refraction: 0,
                                    padding: const EdgeInsets.all(24),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.auto_awesome,
                                          color: Colors.white,
                                          size: 48,
                                        ),
                                        const SizedBox(height: 12),
                                        const Text(
                                          'Liquid Glass Renderer',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                            shadows: [
                                              Shadow(
                                                color: Colors.black54,
                                                blurRadius: 8,
                                                offset: Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Background captured with glass effect',
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(
                                              0.9,
                                            ),
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  LiquidGlassRenderer(
                                    width: double.infinity,
                                    height: 150,
                                    blurIntensity: 20,
                                    distortion: 0,
                                    reflection: 1,
                                    opacity: 5,
                                    lightPosition: const Offset(0, 0),
                                    refraction: 1,
                                    padding: const EdgeInsets.all(20),
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(16),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: [
                                        Column(
                                          children: [
                                            Icon(
                                              Icons.image,
                                              color: Colors.white,
                                              size: 32,
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                              'Image',
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Column(
                                          children: [
                                            Icon(
                                              Icons.video_library,
                                              color: Colors.white,
                                              size: 32,
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                              'Video',
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Column(
                                          children: [
                                            Icon(
                                              Icons.music_note,
                                              color: Colors.white,
                                              size: 32,
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                              'Audio',
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  const Text(
                                    'This renderer captures the background behind it and applies shader-based liquid glass effects with distortion, refraction, and reflection.',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ]),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Draggable floating button
          Positioned(
            left: _draggableButtonPosition.dx,
            top: _draggableButtonPosition.dy,
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  _draggableButtonPosition = Offset(
                    (_draggableButtonPosition.dx + details.delta.dx).clamp(
                      0.0,
                      screenSize.width - 200,
                    ),
                    (_draggableButtonPosition.dy + details.delta.dy).clamp(
                      0.0,
                      screenSize.height - 100,
                    ),
                  );
                });
              },
              child: ShaderGlassButton(
                text: 'Drag Me!',
                icon: Icons.touch_app,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Draggable button tapped!'),
                      backgroundColor: Colors.black54,
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                distortion: 0.9,
                reflection: 0.9,
                blurIntensity: 12,
                animated: true,
              ),
            ),
          ),
          // Draggable floating renderer
          Positioned(
            left: _draggableRendererPosition.dx,
            top: _draggableRendererPosition.dy,
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  _draggableRendererPosition = Offset(
                    (_draggableRendererPosition.dx + details.delta.dx).clamp(
                      0.0,
                      screenSize.width - 250,
                    ),
                    (_draggableRendererPosition.dy + details.delta.dy).clamp(
                      0.0,
                      screenSize.height - 200,
                    ),
                  );
                });
              },
              child: LiquidGlassRenderer(
                width: 250,
                height: 180,
                blurIntensity: 10.0,
                distortion: 0,
                reflection: 0,
                refraction: 0,
                edgeWidth: 0.05,

                padding: const EdgeInsets.all(20),
                borderRadius: const BorderRadius.all(Radius.circular(20)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      color: Colors.white,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Drag Renderer',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            color: Colors.black54,
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Background captured',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ...children,
      ],
    );
  }

  Widget _buildChip(String label) {
    return LiquidGlass(
      blurIntensity: 15.0,
      opacity: 0.2,
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
