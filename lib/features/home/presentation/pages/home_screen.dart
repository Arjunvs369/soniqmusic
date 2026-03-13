import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:soniq/core/services/audio_handler.dart';
import 'package:soniq/features/home/presentation/screens/liked_songs_screen.dart';
import '../screens/upgrade_screen.dart';
import '../screens/cyberdrive_mix_screen.dart';
import '../screens/discovery_screen.dart';
import '../screens/echoes_silence_screen.dart';
import '../screens/kairos_void_screen.dart';
import '../screens/lumina_screen.dart';
import '../screens/midnight_session_screen.dart';
import '../screens/neon_nights_screen.dart';
import '../screens/recommended_today_screen.dart';
import '../screens/pop_screen.dart';

class SoniqPremiumScreen extends StatefulWidget {
  const SoniqPremiumScreen({super.key});

  @override
  State<SoniqPremiumScreen> createState() => _SoniqPremiumScreenState();
}

class _SoniqPremiumScreenState extends State<SoniqPremiumScreen>
    with TickerProviderStateMixin {
  late AnimationController _particleController;
  late AnimationController _glowController;
  late AnimationController _shimmerController;
  late AnimationController _auraController;
  late Animation<double> _shimmerValue;
  late Animation<double> _auraPulse;
  
  final List<_GoldParticle> _particles = List.generate(
    25,
    (index) => _GoldParticle(),
  );

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _auraController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _shimmerValue = Tween<double>(begin: -1.0, end: 2.0).animate(_shimmerController);
    _auraPulse = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _auraController, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _particleController.dispose();
    _glowController.dispose();
    _shimmerController.dispose();
    _auraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Premium Cinematic Background
          _buildCinematicBackground(),
          _buildAtmosphericParticles(),

          // 2. Main Content
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  _buildHeader(context),
                  const SizedBox(height: 25),
                  _buildPremiumBanner(context),
                  const SizedBox(height: 25),
                  _buildLikedSongsCard(context),
                  const SizedBox(height: 35),
                  _sectionHeader("Recently Played"),
                  _buildRecentlyPlayed(context),
                  const SizedBox(height: 35),
                  _sectionHeader("Recommended for You"),
                  _buildRecommendedForYou(context),
                  const SizedBox(height: 35),
                  _sectionHeader("Recommended for Today"),
                  _buildRecommendedForToday(context),
                  const SizedBox(height: 35),
                  _buildArtistOfTheDay(context),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCinematicBackground() {
    return AnimatedBuilder(
      animation: Listenable.merge([_glowController, _auraController]),
      builder: (context, child) {
        return Stack(
          children: [
            // Deep Grain Texture Overlay (Subtle)
            Positioned.fill(
              child: Opacity(
                opacity: 0.03,
                child: Image.network(
                  'https://www.transparenttextures.com/patterns/carbon-fibre.png',
                  repeat: ImageRepeat.repeat,
                ),
              ),
            ),
            
            // Breathing Ambient Aura (Top Right)
            Positioned(
              top: -100,
              right: -50,
              child: Transform.scale(
                scale: _auraPulse.value,
                child: _blurCircle(
                  450,
                  const Color(0xFFC5A059).withOpacity(0.08),
                ),
              ),
            ),

            // Soft Sweeping Glow (Bottom Left)
            Positioned(
              bottom: -150 + (50 * _glowController.value),
              left: -150,
              child: _blurCircle(
                600,
                const Color(0xFFFFD700).withOpacity(0.04),
              ),
            ),

            // Light Leak / Sweep effect
            Positioned.fill(
              child: ShaderMask(
                shaderCallback: (bounds) {
                  return LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    stops: [
                      _glowController.value - 0.4,
                      _glowController.value,
                      _glowController.value + 0.4,
                    ],
                    colors: [
                      Colors.transparent,
                      const Color(0xFFC5A059).withOpacity(0.015),
                      Colors.transparent,
                    ],
                  ).createShader(bounds);
                },
                blendMode: BlendMode.srcATop,
                child: Container(color: Colors.transparent),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAtmosphericParticles() {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: _GoldDustPainter(_particles, _particleController.value),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: 8),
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
                    width: 100,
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
      ],
    );
  }

  Widget _buildPremiumBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFFC5A059), Color(0xFF8E6E3A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFC5A059).withOpacity(0.3),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned(
            right: -30,
            bottom: -30,
            child: Opacity(
              opacity: 0.2,
              child: Icon(Icons.stars_rounded, size: 160, color: Colors.black),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  "MEMBERSHIP PLAN",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "UPGRADE TO\nPREMIUM",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Colors.black,
                  height: 1.1,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Experience high-fidelity sound\nand zero interruptions.",
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 13,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const UpgradeScreen()),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: const Color(0xFFC5A059),
                  elevation: 12,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                ),
                child: const Text(
                  "Upgrade Now",
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLikedSongsCard(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LikedSongsScreen()),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFFC5A059).withOpacity(0.1),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFC5A059).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.favorite, color: Color(0xFFC5A059)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Liked Songs",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      ValueListenableBuilder<List<Map<String, String>>>(
                        valueListenable: LikedSongsManager.likedTracksNotifier,
                        builder: (context, likedTracks, child) {
                          return Text(
                            "${likedTracks.length} curated spatial tracks",
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.35),
                              fontSize: 11,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    final tracks = LikedSongsManager.likedTracks;
                    if (tracks.isNotEmpty) {
                      final queue = tracks
                          .map(
                            (t) => {
                              'path': t['audioSource'] ?? '',
                              'isLocal': t['isLocal'] == 'true',
                              'title': t['title'] ?? 'Unknown',
                              'artist': t['artist'] ?? 'Unknown',
                              'image': t['image'] ?? '',
                            },
                          )
                          .toList();

                      SoniqAudioHandler().setQueue(queue).then((_) {
                        SoniqAudioHandler().resume();
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Playing Liked Songs..."),
                          backgroundColor: Color(0xFFC5A059),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFC5A059), Color(0xFF8E6E3A)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.black,
                      size: 28,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildRecentlyPlayed(BuildContext context) {
    return SizedBox(
      height: 220,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _recentItem(
            context,
            const NeonNightsScreen(),
            "Neon Nights",
            "High Energy Mix",
            "assets/images/oorum_blood_album_cover_1773315267151.png",
          ),
          _recentItem(
            context,
            const EchoesSilenceScreen(),
            "Echoes of Silence",
            "Ambient Soul",
            "assets/images/ay_hairathe_album_cover_1773316159886.png",
          ),
          _recentItem(
            context,
            const PopScreen(),
            "Pop Fusion",
            "Mainstream Hits",
            "assets/images/manasilaayo_album_cover_1773324700759.png",
          ),
        ],
      ),
    );
  }

  Widget _recentItem(
    BuildContext context,
    Widget screen,
    String title,
    String sub,
    String assetPath,
  ) {
    return GestureDetector(
      onTap: () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  assetPath,
                  height: 160,
                  width: 160,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              sub,
              style: TextStyle(
                color: Colors.white.withOpacity(0.3),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendedForYou(BuildContext context) {
    return SizedBox(
      height: 130,
      child: ListView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        children: [
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CyberdriveMixScreen()),
            ),
            child: _wideCard(
              "Cyberdrive Mix",
              "SYNTHWAVE",
              const Color(0xFFC5A059),
              "assets/images/home_wide_synth.png",
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MidnightSessionScreen()),
            ),
            child: _wideCard(
              "Midnight Session",
              "DEEP HOUSE",
              const Color(0xFFFFD700),
              "assets/images/home_wide_lounge.png",
            ),
          ),
        ],
      ),
    );
  }

  Widget _wideCard(
    String title,
    String tag,
    Color accentColor,
    String assetPath,
  ) {
    return Container(
      width: 260,
      margin: const EdgeInsets.only(right: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: accentColor.withOpacity(0.1)),
        image: DecorationImage(
          image: AssetImage(assetPath),
          fit: BoxFit.cover,
          opacity: 0.15,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              tag,
              style: const TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w900,
                color: Colors.black,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 16,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendedForToday(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RecommendedTodayScreen()),
            ),
            child: _vibeCard(
              "Daily Fresh",
              "Curated for you",
              Icons.auto_awesome,
              const Color(0xFFC5A059),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DiscoveryScreen()),
            ),
            child: _vibeCard(
              "Discover New",
              "Rising artists",
              Icons.graphic_eq,
              const Color(0xFFFFD700),
            ),
          ),
        ),
      ],
    );
  }

  Widget _vibeCard(String title, String sub, IconData icon, Color accentColor) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: accentColor.withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 80,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(icon, size: 32, color: accentColor),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                sub,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.3),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildArtistOfTheDay(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        image: const DecorationImage(
          image: AssetImage("assets/images/home_artist_hero.png"),
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: LinearGradient(
                colors: [Colors.black.withOpacity(0.0), Colors.black],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.3, 1.0],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 140),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFC5A059).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFC5A059).withOpacity(0.2),
                        ),
                      ),
                      child: const Text(
                        "ARTIST OF THE DAY",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: Color.fromARGB(255, 12, 12, 12),
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "KAIROS VOID",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "The architect of futuristic soundscapes returns with 'Elysium'.",
                  style: TextStyle(
                    color: Color.fromARGB(255, 246, 243, 242),
                    height: 1.5,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 35),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFC5A059).withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const KairosVoidScreen(),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC5A059),
                      foregroundColor: Colors.black,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 16,
                      ),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded, size: 28),
                    label: const Text(
                      "Listen Now",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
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
  double size = math.Random().nextDouble() * 2 + 0.5;
  double speed = math.Random().nextDouble() * 0.15 + 0.05;
  double opacity = math.Random().nextDouble() * 0.3 + 0.1;
  double phase = math.Random().nextDouble() * math.pi * 2;
}

class _GoldDustPainter extends CustomPainter {
  final List<_GoldParticle> particles;
  final double animationValue;

  _GoldDustPainter(this.particles, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    for (var p in particles) {
      // Atmospheric drift logic
      double currentY = (p.y * size.height - (animationValue * p.speed * 400)) % size.height;
      double horizontalDrift = math.sin(animationValue * math.pi * 2 + p.phase) * 15;
      double currentX = (p.x * size.width + horizontalDrift) % size.width;
      
      // Dynamic opacity for "sparkle" effect
      double blink = 0.6 + 0.4 * math.sin(animationValue * math.pi * 8 + p.phase);
      paint.color = const Color(0xFFC5A059).withOpacity(p.opacity * blink);
      
      canvas.drawCircle(Offset(currentX, currentY), p.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GoldDustPainter oldDelegate) => true;
}
