import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _controller = PageController();
  int _currentPage = 0;
  final int _totalSteps = 4;
  late AnimationController _particleController;
  late AnimationController _shimmerController;
  late Animation<double> _shimmerValue;
  final List<_GoldParticle> _particles = List.generate(
    20,
    (index) => _GoldParticle(),
  );

  @override
  void initState() {
    super.initState();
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
    _particleController.dispose();
    _shimmerController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // 1. Premium Background Layer
          Container(color: Colors.black),
          _buildParticleLayer(),

          // 2. Animated Deep Glows
          _buildBackgroundGlows(),

          // 2. Main Content
          PageView(
            controller: _controller,
            onPageChanged: (index) => setState(() => _currentPage = index),
            physics: const BouncingScrollPhysics(),
            children: [
              _buildStep1(), // Welcome
              _buildStep2(), // Vote on Vibe
              _buildStep3(), // Sound for every moment
              _buildStep4(), // Immersive Experience
            ],
          ),

          // 3. Skip Button (Top Right)
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: TextButton(
                  onPressed: () => _navigateToAuth(),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFC5A059),
                  ),
                  child: const Text(
                    "SKIP",
                    style: TextStyle(
                      letterSpacing: 2,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 4. Bottom Navigation Area
          Positioned(
            bottom: 60,
            left: 30,
            right: 30,
            child: Column(
              children: [
                _buildIndicator(),
                const SizedBox(height: 40),
                _buildMainButton(),
                const SizedBox(height: 25),
                // Animated Back Button
                AnimatedOpacity(
                  opacity: _currentPage > 0 ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: GestureDetector(
                    onTap: _currentPage > 0
                        ? () => _controller.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.ease,
                          )
                        : null,
                    child: const Text(
                      "BACK",
                      style: TextStyle(
                        color: Color(0xFFC5A059),
                        fontSize: 11,
                        letterSpacing: 2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Background Visuals ---

  Widget _buildBackgroundGlows() {
    return Stack(
      children: [
        AnimatedPositioned(
          duration: const Duration(seconds: 3),
          curve: Curves.easeInOut,
          top: _currentPage % 2 == 0 ? -150 : 250,
          right: _currentPage % 2 == 0 ? -100 : 200,
          child: _blurCircle(450, const Color(0xFFC5A059).withOpacity(0.08)),
        ),
        AnimatedPositioned(
          duration: const Duration(seconds: 3),
          curve: Curves.easeInOut,
          bottom: _currentPage % 2 == 0 ? 50 : -200,
          left: _currentPage % 2 == 0 ? -150 : 250,
          child: _blurCircle(400, const Color(0xFFFFD700).withOpacity(0.05)),
        ),
      ],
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

  // --- Step Pages ---

  Widget _buildStep1() {
    return _buildPageLayout(
      visual: Container(
        height: 340,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFC5A059).withOpacity(0.2),
              blurRadius: 50,
              offset: const Offset(0, 20),
            ),
          ],
          image: const DecorationImage(
            image: AssetImage('assets/images/onboarding_step1.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40),
            gradient: LinearGradient(
              colors: [
                Colors.black.withOpacity(0.0),
                Colors.black.withOpacity(0.6),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ),
      title: Column(
        children: [
          AnimatedBuilder(
            animation: _shimmerValue,
            builder: (context, child) {
              return Stack(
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
                      width: 180,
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
              );
            },
          ),
          const SizedBox(height: 10),
          const Text(
            "Welcome to the Era of Spatial Sound",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w300,
              color: Color(0xFFC5A059),
              letterSpacing: 2,
            ),
          ),
        ],
      ),
      subtitle: "The future of sound ",
    );
  }

  Widget _buildStep2() {
    return _buildPageLayout(
      visual: Container(
        height: 340,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFC5A059).withOpacity(0.2),
              blurRadius: 50,
              offset: const Offset(0, 20),
            ),
          ],
          image: const DecorationImage(
            image: AssetImage('assets/images/onboarding_step2.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40),
            gradient: LinearGradient(
              colors: [
                Colors.black.withOpacity(0.0),
                Colors.black.withOpacity(0.6),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ),
      title: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            height: 1.1,
            letterSpacing: -0.5,
          ),
          children: [
            const TextSpan(text: "Enter the\n"),
            TextSpan(
              text: "Soundscape",
              style: TextStyle(
                color: const Color(0xFFC5A059),
                shadows: [
                  Shadow(
                    color: const Color(0xFFC5A059).withOpacity(0.5),
                    blurRadius: 20,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      subtitle:
          "Where every note surrounds you and every moment resonates in space.",
    );
  }

  Widget _buildStep3() {
    return _buildPageLayout(
      visual: Container(
        height: 340,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFC5A059).withOpacity(0.2),
              blurRadius: 50,
              offset: const Offset(0, 20),
            ),
          ],
          image: const DecorationImage(
            image: AssetImage('assets/images/onboarding_step3.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40),
            gradient: LinearGradient(
              colors: [
                Colors.black.withOpacity(0.0),
                Colors.black.withOpacity(0.6),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ),
      title: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            height: 1.1,
            letterSpacing: -0.5,
          ),
          children: [
            const TextSpan(text: "Sound For Every\n"),
            TextSpan(
              text: "Moment.",
              style: TextStyle(
                color: const Color(0xFFC5A059),
                shadows: [
                  Shadow(
                    color: const Color(0xFFC5A059).withOpacity(0.5),
                    blurRadius: 20,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      subtitle: "Spatial audio recommended to your mood.",
    );
  }

  Widget _buildStep4() {
    return _buildPageLayout(
      visual: Container(
        height: 340,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFC5A059).withOpacity(0.2),
              blurRadius: 50,
              offset: const Offset(0, 20),
            ),
          ],
          image: const DecorationImage(
            image: AssetImage('assets/images/onboarding_step4.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40),
            gradient: LinearGradient(
              colors: [
                Colors.black.withOpacity(0.0),
                Colors.black.withOpacity(0.6),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ),
      title: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            height: 1.1,
            letterSpacing: -0.5,
          ),
          children: [
            const TextSpan(text: "Immersive\n"),
            TextSpan(
              text: "Experience",
              style: TextStyle(
                color: const Color(0xFFC5A059),
                shadows: [
                  Shadow(
                    color: const Color(0xFFC5A059).withOpacity(0.5),
                    blurRadius: 20,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      subtitle: "Experience the music like never before.",
    );
  }
  // --- Shared Premium Elements ---

  Widget _buildPageLayout({
    required Widget visual,
    required Widget title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          visual,
          const SizedBox(height: 60),
          title,
          const SizedBox(height: 20),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 16,
              height: 1.4,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 120),
        ],
      ),
    );
  }

  Widget _voteItem(
    String title,
    String artist,
    String votes,
    bool isActive, {
    bool isLocked = false,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primaryPurple.withOpacity(0.1)
                : Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive
                  ? AppColors.primaryPurple.withOpacity(0.3)
                  : Colors.white.withOpacity(0.05),
            ),
          ),
          child: Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.white10,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: isLocked ? Colors.white24 : Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      artist,
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primaryPurple : Colors.white10,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  votes,
                  style: TextStyle(
                    color: isActive ? Colors.black : Colors.white24,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _radarIcon(IconData icon, String label, bool active) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: active
                ? AppColors.primaryPurple
                : Colors.white.withOpacity(0.05),
            shape: BoxShape.circle,
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.primaryPurple.withOpacity(0.3),
                      blurRadius: 20,
                    ),
                  ]
                : null,
          ),
          child: Icon(
            icon,
            color: active ? Colors.black : Colors.white38,
            size: 28,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : Colors.white24,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        _totalSteps,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 5),
          height: 6,
          width: _currentPage == index ? 24 : 6,
          decoration: BoxDecoration(
            color: _currentPage == index
                ? const Color(0xFFC5A059)
                : Colors.white10,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }

  Widget _buildMainButton() {
    return Container(
      width: double.infinity,
      height: 65,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFFC5A059), Color(0xFF8E6E3A)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFC5A059).withOpacity(0.3),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        onPressed: () {
          if (_currentPage < _totalSteps - 1) {
            _controller.nextPage(
              duration: const Duration(milliseconds: 500),
              curve: Curves.fastOutSlowIn,
            );
          } else {
            _navigateToAuth();
          }
        },
        child: Text(
          _currentPage == _totalSteps - 1 ? "GET STARTED" : "CONTINUE",
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: Colors.black,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }

  void _navigateToAuth() {
    // Navigation Logic to SignUp
    Navigator.pushReplacementNamed(context, '/signup');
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
