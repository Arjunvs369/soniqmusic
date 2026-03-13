import 'package:flutter/material.dart';
import 'package:soniq/core/services/audio_handler.dart';
import 'dart:ui';
import 'dart:math' as math;

class LikedSongsScreen extends StatefulWidget {
  const LikedSongsScreen({super.key});

  @override
  State<LikedSongsScreen> createState() => _LikedSongsScreenState();
}

class _LikedSongsScreenState extends State<LikedSongsScreen>
    with TickerProviderStateMixin {
  late AnimationController _particleController;
  late AnimationController _glowController;
  final List<_GoldParticle> _particles = List.generate(
    15,
    (index) => _GoldParticle(),
  );

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);

    // Auto-play liked songs
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoPlayLikedSongs();
    });
  }

  void _autoPlayLikedSongs() {
    final tracks = LikedSongsManager.likedTracks;
    if (tracks.isNotEmpty) {
      final queue = tracks.map((t) => {
        'path': t['audioSource'] ?? '',
        'isLocal': t['isLocal'] == 'true',
        'title': t['title'] ?? 'Unknown',
        'artist': t['artist'] ?? 'Unknown',
        'image': t['image'] ?? '',
      }).toList();
      
      SoniqAudioHandler().setQueue(queue).then((_) {
        SoniqAudioHandler().resume();
      });
    }
  }

  @override
  void dispose() {
    _particleController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Premium Animated Background
          _buildAnimatedBackground(),
          _buildParticleLayer(),

          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // 1. Premium Header with Gold Gradient
              SliverAppBar(
                expandedHeight: 380,
                pinned: true,
                stretch: true,
                backgroundColor: Colors.black.withOpacity(0.8),
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground],
                  background: Stack(
                    alignment: Alignment.center,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),
                          // Glowing Gold Heart Centerpiece
                          Container(
                            height: 180,
                            width: 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFFC5A059), Color(0xFFFFD700)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFFC5A059,
                                  ).withOpacity(0.4),
                                  blurRadius: 50,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.favorite_rounded,
                              color: Colors.black,
                              size: 85,
                            ),
                          ),
                          const SizedBox(height: 30),
                          const Text(
                            "LIKED SONGS",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2.0,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.1),
                              ),
                            ),
                            child: Text(
                              "${LikedSongsManager.likedTracks.length} YOUR FAVOURITES",
                              style: const TextStyle(
                                color: Color(0xFFC5A059),
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // 2. Play & Shuffle Controls
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                  child: Row(
                    children: [
                      // Large Play Button
                      GestureDetector(
                        onTap: () => _autoPlayLikedSongs(),
                        child: Container(
                          height: 56,
                          width: 56,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFFC5A059), Color(0xFF8E6E3A)],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xFFC5A059),
                                blurRadius: 15,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.black,
                            size: 36,
                          ),
                        ),
                      ),
                      const SizedBox(width: 25),
                      const Icon(
                        Icons.shuffle_rounded,
                        color: Colors.white54,
                        size: 24,
                      ),
                    ],
                  ),
                ),
              ),

              // 3. The Tracklist
              ValueListenableBuilder<List<Map<String, String>>>(
                valueListenable: LikedSongsManager.likedTracksNotifier,
                builder: (context, likedTracks, child) {
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: likedTracks.isEmpty
                        ? const SliverFillRemaining(
                            child: Center(
                              child: Text(
                                "No liked songs yet.",
                                style: TextStyle(
                                  color: Colors.white24,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final track = likedTracks[index];
                                return GestureDetector(
                                  onTap: () {
                                    final queue = likedTracks.map((t) => {
                                      'path': t['audioSource'] ?? '',
                                      'isLocal': t['isLocal'] == 'true',
                                      'title': t['title'] ?? 'Unknown',
                                      'artist': t['artist'] ?? 'Unknown',
                                      'image': t['image'] ?? '',
                                    }).toList();
                                    
                                    SoniqAudioHandler().setQueue(queue, initialIndex: index).then((_) {
                                      SoniqAudioHandler().resume();
                                    });
                                  },
                                  child: _buildTrackTile(
                                    title: track['title'] ?? 'Unknown',
                                    artist: (track['artist'] ?? 'Unknown').toUpperCase(),
                                    img: track['image'] ?? "https://picsum.photos/seed/${index + 100}/200",
                                  ),
                                );
                              },
                              childCount: likedTracks.length,
                            ),
                          ),
                  );
                },
              ),

              // Bottom Spacing
              const SliverToBoxAdapter(child: SizedBox(height: 150)),
            ],
          ),

          if (LikedSongsManager.likedTracks.isNotEmpty)
            Positioned(
              bottom: 30,
              left: 15,
              right: 15,
              child: StreamBuilder<int?>(
                stream: SoniqAudioHandler().currentIndexStream,
                builder: (context, snapshot) {
                  return _buildMiniPlayer();
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMiniPlayer() {
    final meta = SoniqAudioHandler().currentMetadata;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          height: 85,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFC5A059).withValues(alpha: 0.1)),
          ),
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: (meta['image'] ?? '').isEmpty
                            ? Container(
                                width: 50,
                                height: 50,
                                color: Colors.white.withValues(alpha: 0.05),
                                child: const Icon(Icons.music_note_rounded, color: Color(0xFFC5A059), size: 20),
                              )
                            : meta['image']!.startsWith('http')
                                ? Image.network(meta['image']!, width: 50, height: 50, fit: BoxFit.cover)
                                : Image.asset(meta['image']!, width: 50, height: 50, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              meta['title']!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              meta['artist']!,
                              style: const TextStyle(
                                color: Color(0xFFC5A059),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      StreamBuilder<bool>(
                        stream: SoniqAudioHandler().playingStream,
                        builder: (context, snapshot) {
                          final playing = snapshot.data ?? false;
                          return IconButton(
                            icon: Icon(
                              playing ? Icons.pause_circle_filled : Icons.play_circle_filled,
                              color: const Color(0xFFC5A059),
                              size: 45,
                            ),
                            onPressed: () => playing ? SoniqAudioHandler().pause() : SoniqAudioHandler().resume(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              StreamBuilder<Duration>(
                stream: SoniqAudioHandler().positionStream,
                builder: (context, snapshot) {
                  final pos = snapshot.data ?? Duration.zero;
                  // For simplicity in mini player, we use the progress bar from AudioPlayer
                  return StreamBuilder<Duration?>(
                    stream: SoniqAudioHandler().durationStream,
                    builder: (context, durSnapshot) {
                      final total = durSnapshot.data ?? Duration.zero;
                      return LinearProgressIndicator(
                        value: total.inMilliseconds > 0 ? pos.inMilliseconds / total.inMilliseconds : 0.0,
                        backgroundColor: Colors.white.withValues(alpha: 0.05),
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFC5A059)),
                        minHeight: 2,
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrackTile({
    required String title,
    required String artist,
    required String img,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 8,
              ),
              leading: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: img.startsWith('http')
                      ? Image.network(
                          img,
                          width: 55,
                          height: 55,
                          fit: BoxFit.cover,
                        )
                      : Image.asset(
                          img,
                          width: 55,
                          height: 55,
                          fit: BoxFit.cover,
                        ),
                ),
              ),
              title: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  letterSpacing: 0.5,
                ),
              ),
              subtitle: Text(
                artist,
                style: TextStyle(
                  color: const Color(0xFFC5A059).withOpacity(0.7),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              trailing: PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_horiz_rounded,
                  color: Colors.white54,
                ),
                color: const Color(0xFF1A1A1A),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: const BorderSide(color: Colors.white10),
                ),
                onSelected: (value) {
                  if (value == 'remove') {
                    LikedSongsManager.removeTrack(title);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'remove',
                    child: Row(
                      children: [
                        Icon(Icons.favorite_rounded, color: Colors.redAccent.withOpacity(0.8), size: 18),
                        const SizedBox(width: 12),
                        const Text(
                          "Remove from Liked",
                          style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return Stack(
          children: [
            Positioned(
              top: -100 + (20 * _glowController.value),
              right: -50,
              child: _blurCircle(
                450,
                const Color(0xFFC5A059).withOpacity(0.08),
              ),
            ),
            Positioned(
              bottom: -50 - (20 * _glowController.value),
              left: -100,
              child: _blurCircle(
                500,
                const Color(0xFFFFD700).withOpacity(0.05),
              ),
            ),
          ],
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

// Global Manager for Liked Songs
class LikedSongsManager {
  static final ValueNotifier<List<Map<String, String>>> likedTracksNotifier =
      ValueNotifier<List<Map<String, String>>>([]);

  static List<Map<String, String>> get likedTracks => likedTracksNotifier.value;

  static void addTrack(
    BuildContext context, {
    required String title,
    required String artist,
    required String image,
    required String audioSource,
    bool isLocal = true,
  }) {
    // Avoid duplicates
    final exists = likedTracks.any((t) => t['title'] == title);
    if (!exists) {
      final newList = List<Map<String, String>>.from(likedTracks);
      newList.add({
        'title': title,
        'artist': artist,
        'image': image,
        'audioSource': audioSource,
        'isLocal': isLocal.toString(),
      });
      likedTracksNotifier.value = newList;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"$title" added to Liked Songs'),
          duration: const Duration(seconds: 1),
          backgroundColor: const Color(0xFFC5A059),
        ),
      );
    } else {
      // If it exists, remove it (toggle behavior)
      removeTrack(title);
    }
  }

  static void removeTrack(String title) {
    final newList = List<Map<String, String>>.from(likedTracks);
    newList.removeWhere((t) => t['title'] == title);
    likedTracksNotifier.value = newList;
  }

  static bool isLiked(String title) {
    return likedTracks.any((t) => t['title'] == title);
  }
}
