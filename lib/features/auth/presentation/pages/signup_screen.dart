import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen>
    with TickerProviderStateMixin {
  bool isSignUp = true;
  late AnimationController _floatingController;
  late AnimationController _particleController;
  late AnimationController _shimmerController;
  late Animation<double> _shimmerValue;
  final List<_GoldParticle> _particles = List.generate(
    20,
    (index) => _GoldParticle(),
  );
  final List<_GlassStar> _stars = List.generate(
    8,
    (index) => _GlassStar(),
  );

  @override
  void initState() {
    super.initState();
    // Animation for the background floating effect
    _floatingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat(reverse: true);

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _shimmerValue = Tween<double>(begin: -1.0, end: 2.0).animate(_shimmerController);
  }

  @override
  void dispose() {
    _floatingController.dispose();
    _particleController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Matching exact Onboarding black
      body: Stack(
        children: [
          // 1. Animated Deep Glows & Particles
          _buildBackgroundGlows(),
          _buildStarLayer(),
          _buildParticleLayer(),

          // 2. Main Content
          Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 30.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 50),
                  // Premium Metallic Logo
                  _buildMetallicLogo(),

                  const Text(
                    "REDEFINING SPATIAL SOUND",
                    style: TextStyle(
                      color: Colors.white24,
                      letterSpacing: 6,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 60),

                  // 3. Ultra-Glass Card
                  _buildUltraGlassCard(
                    child: Column(
                      children: [
                        _buildPremiumToggle(),
                        const SizedBox(height: 40),
                        _buildPremiumTextField(
                          Icons.alternate_email_rounded,
                          "name@soniq.com",
                          "EMAIL IDENTITY",
                        ),
                        const SizedBox(height: 25),
                        _buildPremiumTextField(
                          Icons.lock_open_rounded,
                          "••••••••",
                          "SECURITY KEY",
                          isPassword: true,
                        ),
                        const SizedBox(height: 45),
                        _buildPremiumButton(
                          isSignUp ? "INITIALIZE ACCOUNT" : "AUTHENTICATE",
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- PREMIUM WIDGETS ---

  Widget _buildMetallicLogo() {
    return AnimatedBuilder(
      animation: _shimmerValue,
      builder: (context, child) {
        return Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                ColorFiltered(
                  colorFilter: const ColorFilter.matrix(<double>[
                    1, 0, 0, 0, 0,
                    0, 1, 0, 0, 0,
                    0, 0, 1, 0, 0,
                    0.4, 0.4, 0.2, 0, 0,
                  ]),
                  child: Image.asset(
                    'assets/images/ChatGPT Image Mar 4, 2026, 10_49_03 PM.png',
                    width: 200,
                  ),
                ),
                Positioned.fill(
                  child: ShaderMask(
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
                          Colors.white.withOpacity(0.35),
                          Colors.transparent,
                        ],
                      ).createShader(bounds);
                    },
                    child: Container(color: Colors.white.withOpacity(0.01)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        );
      },
    );
  }

  // --- PREMIUM WIDGETS AND EFFECTS ---

  Widget _buildBackgroundGlows() {
    return Stack(
      children: [
        AnimatedPositioned(
          duration: const Duration(seconds: 3),
          curve: Curves.easeInOut,
          top: -150 + (30 * _floatingController.value),
          right: -100 + (20 * _floatingController.value),
          child: _blurCircle(450, const Color(0xFFC5A059).withOpacity(0.08)),
        ),
        AnimatedPositioned(
          duration: const Duration(seconds: 3),
          curve: Curves.easeInOut,
          bottom: 50 - (40 * _floatingController.value),
          left: -150 + (30 * _floatingController.value),
          child: _blurCircle(400, const Color(0xFFFFD700).withOpacity(0.05)),
        ),
      ],
    );
  }

  Widget _buildStarLayer() {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: _GlassStarPainter(_stars, _particleController.value),
        );
      },
    );
  }

  Widget _buildParticleLayer() {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return Stack(
          children: _particles.map((p) {
            return Positioned(
              left: p.x * MediaQuery.of(context).size.width,
              top:
                  (p.y * MediaQuery.of(context).size.height -
                      (_particleController.value * p.speed * 200)) %
                  MediaQuery.of(context).size.height,
              child: Opacity(
                opacity: p.opacity,
                child: Container(
                  width: p.size,
                  height: p.size,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFD700),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildUltraGlassCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(35),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 40,
            spreadRadius: 5,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(35),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
          child: Container(
            padding: const EdgeInsets.all(30),
            color: Colors.white.withOpacity(0.03),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumToggle() {
    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _toggleElement("SIGN UP", isSignUp),
          _toggleElement("LOG IN", !isSignUp),
        ],
      ),
    );
  }

  Widget _toggleElement(String label, bool active) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => isSignUp = (label == "SIGN UP")),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            color: active ? Colors.white.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: active
                ? Border.all(color: Colors.white.withOpacity(0.1))
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : Colors.white24,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumTextField(
    IconData icon,
    String hint,
    String label, {
    bool isPassword = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFFC5A059),
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFC5A059).withOpacity(0.15),
            ),
          ),
          child: TextField(
            obscureText: isPassword,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: const Color(0xFFC5A059), size: 18),
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.white12),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 18),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPremiumButton(String text) {
    return Container(
      width: double.infinity,
      height: 62,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [Color(0xFFC5A059), Color(0xFF8E6E3A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFC5A059).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        onPressed: () => Navigator.pushReplacementNamed(context, '/main'),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 14,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }



  Widget _blurCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _GoldParticle {
  double x = math.Random().nextDouble();
  double y = math.Random().nextDouble();
  double size = math.Random().nextDouble() * 2 + 1;
  double speed = math.Random().nextDouble() * 0.3 + 0.1;
  double opacity = math.Random().nextDouble() * 0.4 + 0.1;
}

class _GlassStar {
  double x = math.Random().nextDouble();
  double y = math.Random().nextDouble();
  double size = math.Random().nextDouble() * 40 + 20;
  double rotation = math.Random().nextDouble() * math.pi * 2;
  double rotationSpeed = (math.Random().nextDouble() - 0.5) * 0.05;
  double driftSpeed = math.Random().nextDouble() * 0.1 + 0.05;
  double opacity = math.Random().nextDouble() * 0.3 + 0.1;
}

class _GlassStarPainter extends CustomPainter {
  final List<_GlassStar> stars;
  final double animationValue;

  _GlassStarPainter(this.stars, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    for (var star in stars) {
      double currentY = (star.y * size.height - (animationValue * star.driftSpeed * 300)) % size.height;
      double currentX = star.x * size.width;
      double currentRotation = star.rotation + (animationValue * star.rotationSpeed * 50);

      canvas.save();
      canvas.translate(currentX, currentY);
      canvas.rotate(currentRotation);

      final Path starPath = _buildStarPath(star.size);

      // Glass Fill Effect
      final Paint fillPaint = Paint()
        ..color = Colors.white.withOpacity(star.opacity)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      canvas.drawPath(starPath, fillPaint);

      // Delicate Golden Border
      final Paint borderPaint = Paint()
        ..color = const Color(0xFFC5A059).withOpacity(0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;

      canvas.drawPath(starPath, borderPaint);

      // Subtle Inner Glow
      final Paint glowPaint = Paint()
        ..color = const Color(0xFFC5A059).withOpacity(0.05)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset.zero, star.size * 0.2, glowPaint);

      canvas.restore();
    }
  }

  Path _buildStarPath(double size) {
    final Path path = Path();
    final double radius = size / 2;
    final double innerRadius = radius * 0.45;
    const int points = 5;

    for (int i = 0; i < points * 2; i++) {
      double r = (i % 2 == 0) ? radius : innerRadius;
      double angle = (i * math.pi) / points - (math.pi / 2);
      double x = r * math.cos(angle);
      double y = r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant _GlassStarPainter oldDelegate) => true;
}
