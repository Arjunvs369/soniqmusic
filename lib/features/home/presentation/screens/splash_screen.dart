import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:soniq/features/onboarding/onboarding_screen.dart';

class SoniqSplashScreen extends StatefulWidget {
  const SoniqSplashScreen({super.key});

  @override
  State<SoniqSplashScreen> createState() => _SoniqSplashScreenState();
}

class _SoniqSplashScreenState extends State<SoniqSplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _waveController;
  late AnimationController _shimmerController;
  late AnimationController _bubbleController;

  late Animation<double> _logoFade;
  late Animation<double> _logoScale;
  late Animation<double> _textFade;
  late Animation<Offset> _textSlide;
  late Animation<double> _shimmerValue;

  final List<GlassBubble> _bubbles = [];

  @override
  void initState() {
    super.initState();

    // 1. Entrance Controller
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    // 2. Continuous Wave Controller
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    // 3. Shimmer Controller
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    // 4. Bubble Animation Controller
    _bubbleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    // Initialize Bubbles
    final random = math.Random();
    for (int i = 0; i < 10; i++) {
      _bubbles.add(
        GlassBubble(
          position: Offset(
            random.nextDouble() * 400,
            random.nextDouble() * 800,
          ),
          velocity: Offset(
            (random.nextDouble() - 0.5) * 1.5,
            (random.nextDouble() - 0.5) * 1.5,
          ),
          radius: 15 + random.nextDouble() * 35,
          opacity: 0.03 + random.nextDouble() * 0.08,
        ),
      );
    }

    // Animations
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
      ),
    );

    _logoScale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
      ),
    );

    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.5, 0.8, curve: Curves.easeIn),
      ),
    );

    _textSlide = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _mainController,
            curve: const Interval(0.5, 0.9, curve: Curves.easeOutCubic),
          ),
        );

    _shimmerValue = Tween<double>(
      begin: -1.0,
      end: 2.0,
    ).animate(_shimmerController);

    _mainController.forward();

    // Navigation
    Timer(const Duration(seconds: 5), () => _navigateToNextScreen());
  }

  void _navigateToNextScreen() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, anim, secAnim) => const OnboardingScreen(),
        transitionsBuilder: (context, anim, secAnim, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 1000),
      ),
    );
  }

  @override
  void dispose() {
    _mainController.dispose();
    _waveController.dispose();
    _shimmerController.dispose();
    _bubbleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Deep Kinetic Background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.5,
                  colors: [Color(0xFF1A1A1A), Colors.black],
                ),
              ),
            ),
          ),

          // 2. Bouncing Glass Bubbles Layer (Golden Bubbles)
          AnimatedBuilder(
            animation: _bubbleController,
            builder: (context, child) {
              for (var bubble in _bubbles) {
                bubble.update(size);
              }
              return CustomPaint(size: size, painter: BubblePainter(_bubbles));
            },
          ),

          // 3. Animated Sonic Waves (Bottom)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 200,
            child: AnimatedBuilder(
              animation: _waveController,
              builder: (context, child) {
                return CustomPaint(
                  painter: SonicWavePainter(_waveController.value),
                );
              },
            ),
          ),

          // 4. Central Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated Logo with Shimmer
                AnimatedBuilder(
                  animation: _mainController,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _logoFade.value,
                      child: Transform.scale(
                        scale: _logoScale.value,
                        child: Stack(
                          children: [
                            ColorFiltered(
                              colorFilter: const ColorFilter.matrix(<double>[
                                1,
                                0,
                                0,
                                0,
                                0,
                                0,
                                1,
                                0,
                                0,
                                0,
                                0,
                                0,
                                1,
                                0,
                                0,
                                0.4,
                                0.4,
                                0.2,
                                0,
                                0,
                              ]),
                              child: Image.asset(
                                'assets/images/ChatGPT Image Mar 4, 2026, 10_49_03 PM.png',
                                width: MediaQuery.of(context).size.width * 0.75,
                              ),
                            ),
                            // Shimmer Overlay
                            Positioned.fill(
                              child: AnimatedBuilder(
                                animation: _shimmerValue,
                                builder: (context, child) {
                                  return ShaderMask(
                                    blendMode: BlendMode.srcATop,
                                    shaderCallback: (bounds) {
                                      return LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        stops: [
                                          _shimmerValue.value - 0.2,
                                          _shimmerValue.value,
                                          _shimmerValue.value + 0.2,
                                        ],
                                        colors: [
                                          Colors.transparent,
                                          Colors.white.withOpacity(0.3),
                                          Colors.transparent,
                                        ],
                                      ).createShader(bounds);
                                    },
                                    child: Container(
                                      color: Colors.white.withOpacity(0.01),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 30),
                // Staggered Text
                FadeTransition(
                  opacity: _textFade,
                  child: SlideTransition(
                    position: _textSlide,
                    child: Column(
                      children: [
                        const Text(
                          "P R E M I U M   S O U N D",
                          style: TextStyle(
                            color: Color(0xFFC5A059),
                            fontSize: 10,
                            letterSpacing: 6,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: 30,
                          height: 2,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFC5A059), Colors.transparent],
                            ),
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 5. Ambient Top Glow
          Positioned(
            top: -100,
            left: MediaQuery.of(context).size.width * 0.25,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFC5A059).withOpacity(0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GlassBubble {
  Offset position;
  Offset velocity;
  double radius;
  double opacity;

  GlassBubble({
    required this.position,
    required this.velocity,
    required this.radius,
    required this.opacity,
  });

  void update(Size size) {
    position += velocity;

    if (position.dx - radius < 0 || position.dx + radius > size.width) {
      velocity = Offset(-velocity.dx, velocity.dy);
    }
    if (position.dy - radius < 0 || position.dy + radius > size.height) {
      velocity = Offset(velocity.dx, -velocity.dy);
    }
  }
}

class BubblePainter extends CustomPainter {
  final List<GlassBubble> bubbles;

  BubblePainter(this.bubbles);

  @override
  void paint(Canvas canvas, Size size) {
    for (var bubble in bubbles) {
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..shader =
            RadialGradient(
              center: const Alignment(-0.3, -0.3),
              colors: [
                const Color(0xFFC5A059).withOpacity(bubble.opacity * 1.8),
                const Color(0xFFC5A059).withOpacity(bubble.opacity * 0.3),
              ],
            ).createShader(
              Rect.fromCircle(center: bubble.position, radius: bubble.radius),
            );

      final borderPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = const Color(0xFFC5A059).withOpacity(bubble.opacity * 2.5);

      // Add a subtle inner shine
      final highlightPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = Colors.white.withOpacity(bubble.opacity * 0.5);

      canvas.drawCircle(bubble.position, bubble.radius, paint);
      canvas.drawCircle(bubble.position, bubble.radius, borderPaint);

      // Draw highlight
      canvas.drawCircle(
        Offset(
          bubble.position.dx - bubble.radius * 0.3,
          bubble.position.dy - bubble.radius * 0.3,
        ),
        bubble.radius * 0.2,
        highlightPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant BubblePainter oldDelegate) => true;
}

class SonicWavePainter extends CustomPainter {
  final double progress;
  SonicWavePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFC5A059).withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path1 = Path();
    final path2 = Path();
    final path3 = Path();

    for (double i = 0; i <= size.width; i++) {
      double y1 =
          100 +
          math.sin((i / size.width * 2 * math.pi) + (progress * 2 * math.pi)) *
              30;
      double y2 =
          120 +
          math.sin((i / size.width * 3 * math.pi) - (progress * 2 * math.pi)) *
              20;
      double y3 =
          90 +
          math.cos(
                (i / size.width * 1.5 * math.pi) + (progress * 2 * math.pi),
              ) *
              40;

      if (i == 0) {
        path1.moveTo(i, y1);
        path2.moveTo(i, y2);
        path3.moveTo(i, y3);
      } else {
        path1.lineTo(i, y1);
        path2.lineTo(i, y2);
        path3.lineTo(i, y3);
      }
    }

    canvas.drawPath(path1, paint);
    paint.color = const Color(0xFFC5A059).withOpacity(0.1);
    canvas.drawPath(path2, paint);
    paint.color = const Color(0xFFFFD700).withOpacity(0.05);
    canvas.drawPath(path3, paint);
  }

  @override
  bool shouldRepaint(covariant SonicWavePainter oldDelegate) => true;
}
