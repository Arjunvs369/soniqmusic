import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../home/presentation/screens/electronic_screen.dart';
import '../../../home/presentation/screens/hip_hop_screen.dart';
import '../../../home/presentation/screens/synthwave_screen.dart';
import '../../../home/presentation/screens/lofi_screen.dart';
import '../../../home/presentation/screens/pop_screen.dart';
import '../../../home/presentation/screens/rock_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final List<Map<String, dynamic>> categories = [
    {
      "name": "Electronic",
      "color": Colors.blueAccent,
      "icon": Icons.waves,
      "image": "assets/images/neon_track1_gold.png",
    },
    {
      "name": "Hip-Hop",
      "color": Colors.amber,
      "icon": Icons.mic,
      "image": "assets/images/home_recent_mic.png",
    },
    {
      "name": "Synthwave",
      "color": Colors.cyanAccent,
      "icon": Icons.keyboard,
      "image": "assets/images/home_wide_synth.png",
    },
    {
      "name": "Lo-Fi",
      "color": Colors.deepOrange,
      "icon": Icons.nightlight_round,
      "image": "assets/images/home_wide_lounge.png",
    },
    {
      "name": "Pop",
      "color": Colors.tealAccent,
      "icon": Icons.star,
      "image": "assets/images/echoes_hero_gold.png",
    },
    {
      "name": "Rock",
      "color": Colors.redAccent,
      "icon": Icons.rocket_launch,
      "image": "assets/images/home_recent_guitar.png",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const _SearchAnimatedBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 10.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "EXPLORE THE UNIVERSE",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                        child: TextField(
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: "Artists, songs, lyrics and more",
                            hintStyle: TextStyle(
                              color: Colors.white.withValues(alpha: 0.4),
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              color: Colors.white.withValues(alpha: 0.6),
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 20,
                              horizontal: 15,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 35),
                  const Text(
                    "Browse Categories",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 1.3,
                            crossAxisSpacing: 15,
                            mainAxisSpacing: 15,
                          ),
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        return _buildCategoryCard(index);
                      },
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

  Widget _buildCategoryCard(int index) {
    final cat = categories[index];
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (index * 100)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: GestureDetector(
              onTap: () {
                Widget screen;
                switch (cat['name']) {
                  case "Electronic":
                    screen = const ElectronicScreen();
                    break;
                  case "Hip-Hop":
                    screen = const HipHopScreen();
                    break;
                  case "Synthwave":
                    screen = const SynthwaveScreen();
                    break;
                  case "Lo-Fi":
                    screen = const LoFiScreen();
                    break;
                  case "Pop":
                    screen = const PopScreen();
                    break;
                  case "Rock":
                    screen = const RockScreen();
                    break;
                  default:
                    screen = const ElectronicScreen();
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => screen),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: (cat['color'] as Color).withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (cat['color'] as Color).withValues(alpha: 0.15),
                      blurRadius: 20,
                      spreadRadius: -5,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        cat['image'],
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.withValues(alpha: 0.2),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.7),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        right: -15,
                        bottom: -10,
                        child: Icon(
                          cat['icon'],
                          size: 90,
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                      Positioned(
                        left: 15,
                        bottom: 15,
                        child: Text(
                          cat['name'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SearchAnimatedBackground extends StatefulWidget {
  const _SearchAnimatedBackground();
  @override
  State<_SearchAnimatedBackground> createState() =>
      _SearchAnimatedBackgroundState();
}

class _SearchAnimatedBackgroundState extends State<_SearchAnimatedBackground>
    with TickerProviderStateMixin {
  late AnimationController _glowController;
  late AnimationController _geometryController;
  final List<_GeometricShape> _shapes = List.generate(
    20,
    (index) => _GeometricShape(),
  );

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _geometryController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
  }

  @override
  void dispose() {
    _glowController.dispose();
    _geometryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(color: const Color(0xFF0F0F1A)),
        ), // Deep Indigo/Black
        AnimatedBuilder(
          animation: _glowController,
          builder: (context, child) {
            return Stack(
              children: [
                _buildGlow(
                  top: -100,
                  left: -50,
                  color: Colors.cyanAccent.withValues(alpha: 0.1),
                  size: 500,
                ),
                _buildGlow(
                  bottom: -150,
                  right: -100,
                  color: Colors.pinkAccent.withValues(alpha: 0.15),
                  size: 600,
                ),
              ],
            );
          },
        ),
        AnimatedBuilder(
          animation: _geometryController,
          builder: (context, child) {
            return Stack(
              children: _shapes.map((s) {
                final progress = (_geometryController.value + s.offset) % 1.0;
                return Positioned(
                  left: s.x * MediaQuery.of(context).size.width,
                  top:
                      (progress * MediaQuery.of(context).size.height * 1.5) -
                      100,
                  child: Transform.rotate(
                    angle:
                        progress * math.pi * 4 * (s.rotateDirection ? 1 : -1),
                    child: Opacity(
                      opacity: (math.sin(progress * math.pi).abs() * s.maxOpacity)
                          .clamp(0.0, 1.0),
                      child: Container(
                        width: s.size,
                        height: s.size,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            s.isCircle ? s.size / 2 : 4,
                          ),
                          border: Border.all(
                            color: s.color.withValues(alpha: 0.6),
                            width: 1.5,
                          ),
                          color: s.isOutline
                              ? Colors.transparent
                              : s.color.withValues(alpha: 0.2),
                          boxShadow: [
                            BoxShadow(
                              color: s.color.withValues(alpha: 0.3),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: Container(color: Colors.black.withValues(alpha: 0.3)),
          ),
        ),
      ],
    );
  }

  Widget _buildGlow({
    double? top,
    double? left,
    double? right,
    double? bottom,
    required Color color,
    required double size,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, Colors.transparent]),
        ),
      ),
    );
  }
}

class _GeometricShape {
  final double x = math.Random().nextDouble();
  final double size = math.Random().nextDouble() * 40 + 10;
  final double offset = math.Random().nextDouble();
  final double maxOpacity = math.Random().nextDouble() * 0.4 + 0.1;
  final bool isCircle = math.Random().nextBool();
  final bool isOutline = math.Random().nextBool();
  final bool rotateDirection = math.Random().nextBool();
  final Color color = [
    Colors.cyanAccent,
    Colors.pinkAccent,
    Colors.purpleAccent,
    Colors.indigoAccent,
  ][math.Random().nextInt(4)];
}
