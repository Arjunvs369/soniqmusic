import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';
import 'package:soniq/features/home/presentation/screens/liked_songs_screen.dart';

// --- DATA MODEL ---
class HipHopTrack {
  final String title;
  final String artist;
  final String audioSource;
  final String image;
  HipHopTrack({
    required this.title,
    required this.artist,
    required this.audioSource,
    required this.image,
  });
}

// --- MOCK DATA (Urban/Hip-Hop Theme) ---
final List<HipHopTrack> hipHopPlaylist = [
  HipHopTrack(
    title: "Chatha Pacha",
    artist: "Shankar Mahadevan, Fejo",
    audioSource:
        "assets/audio/full_video_chatha_pacha_title_track_shankar_siddharth_mahadevan_fejo_shankar_ehsaan_loy.mp3",
    image: "assets/images/chatha_pacha_album_cover_1773324837959.png",
  ),

  HipHopTrack(
    title: "Maine Pyar Kiya",
    artist: "Rish NK, Preity M",
    audioSource:
        "assets/audio/maine_pyar_kiya_welcome_to_mollywood_video_rish_nk_electronic_kili_preity_m_hridhu_haroon.mp3",
    image: "assets/images/digital_ghost_art_1773250034330.png",
  ),
  HipHopTrack(
    title: "Maheshinte Prathikaaram",
    artist: "Fahadh Faasil, Bijibal",
    audioSource:
        "assets/audio/maheshinte_prathikaaram_idukki_song_video_fahadh_faasil_official.mp3",
    image: "assets/images/home_recent_sax.png",
  ),
  HipHopTrack(
    title: "Kudukku",
    artist: "Vineeth Sreenivasan",
    audioSource:
        "assets/audio/kudukku_lyric_video_love_action_drama_song_nivin_pauly_nayanthara_vineeth_sreenivasan_shaan_rahman.mp3",
    image: "assets/images/home_wide_synth.png",
  ),
  HipHopTrack(
    title: "Thalaa",
    artist: "Rahul Raj",
    audioSource:
        "assets/audio/thalaa_video_song_chotta_mumbai_mohanlal_bhavana_siddique_jagathy_indrajith.mp3",
    image: "assets/images/circuit_track_art_1773249996112.png",
  ),
];

class HipHopScreen extends StatefulWidget {
  const HipHopScreen({super.key});

  @override
  State<HipHopScreen> createState() => _HipHopScreenState();
}

class _HipHopScreenState extends State<HipHopScreen> {
  late AudioPlayer _audioPlayer;
  int _currentIndex = 0;
  bool _showMiniPlayer = false;
  final Color hipHopPink = Colors.pinkAccent;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  // --- STREAM FOR INTERACTIVE SEEKBAR ---
  Stream<PositionData> get _positionDataStream =>
      Rx.combineLatest3<Duration, Duration, Duration?, PositionData>(
        _audioPlayer.positionStream,
        _audioPlayer.bufferedPositionStream,
        _audioPlayer.durationStream,
        (position, bufferedPosition, duration) =>
            PositionData(position, bufferedPosition, duration ?? Duration.zero),
      );

  Future<void> _initAndPlay(int index) async {
    setState(() {
      _currentIndex = index;
      _showMiniPlayer = true;
    });
    try {
      final source = hipHopPlaylist[index].audioSource;
      if (source.startsWith('http')) {
        await _audioPlayer.setUrl(source);
      } else {
        await _audioPlayer.setAsset(source);
      }
      _audioPlayer.play();
    } catch (e) {
      debugPrint("Hip-Hop Playback Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const _GoldAnimatedBackground(),
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildHeader("HIP-HOP", const Color(0xFFC5A059)),
              _buildStreetIntro(),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _trackItemLoader(index),
                  childCount: hipHopPlaylist.length,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),

          // --- GOLD MINI PLAYER ---
          if (_showMiniPlayer)
            Positioned(
              bottom: 30,
              left: 15,
              right: 15,
              child: GestureDetector(
                onTap: _openFullPlayer,
                child: _buildMiniPlayer(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _trackItemLoader(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (index * 100)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(opacity: value, child: _buildHipHopTrackTile(index)),
        );
      },
    );
  }

  Widget _buildHeader(String title, Color color) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      stretch: true,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.4),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 16,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: Text(
          title,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w900,
            letterSpacing: 4,
            fontSize: 18,
            shadows: [
              Shadow(color: color.withValues(alpha: 0.5), blurRadius: 10),
            ],
          ),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(hipHopPlaylist[0].image, fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.8),
                    Colors.black,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreetIntro() {
    final color = const Color(0xFFC5A059);
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "URBAN VIBES",
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Heavy bass, sharp lyrics, and the rhythm of the streets.",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHipHopTrackTile(int index) {
    bool isPlaying = _showMiniPlayer && _currentIndex == index;
    final track = hipHopPlaylist[index];
    final color = const Color(0xFFC5A059);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isPlaying
            ? color.withValues(alpha: 0.1)
            : Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isPlaying
              ? color.withValues(alpha: 0.4)
              : Colors.white.withValues(alpha: 0.05),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            onTap: () => _initAndPlay(index),
            leading: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    track.image,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                  ),
                ),
                if (isPlaying)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Icon(Icons.graphic_eq, color: color, size: 24),
                      ),
                    ),
                  ),
              ],
            ),
            title: Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isPlaying ? color : Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 15,
              ),
            ),
            subtitle: Text(
              track.artist.toUpperCase(),
              style: TextStyle(
                color: isPlaying
                    ? color.withValues(alpha: 0.6)
                    : Colors.white38,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
            trailing: ValueListenableBuilder<List<Map<String, String>>>(
              valueListenable: LikedSongsManager.likedTracksNotifier,
              builder: (context, likedTracks, child) {
                final isLiked = LikedSongsManager.isLiked(track.title);
                return IconButton(
                  icon: Icon(
                    isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_outline_rounded,
                    color: isLiked ? color : Colors.white24,
                    size: 22,
                  ),
                  onPressed: () {
                    LikedSongsManager.addTrack(
                      context,
                      title: track.title,
                      artist: track.artist,
                      image: track.image,
                      audioSource: track.audioSource,
                      isLocal: false,
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniPlayer() {
    final song = hipHopPlaylist[_currentIndex];
    final color = const Color(0xFFC5A059);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.95, end: 1.0),
      duration: const Duration(seconds: 2),
      curve: Curves.easeInOutSine,
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: Container(
            height: 85,
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.2),
                  blurRadius: 40,
                  spreadRadius: -5,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: color.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                song.image,
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  song.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "PLATINUM UNIT ACTIVE",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: color,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _PlayPauseBtn(player: _audioPlayer),
                          IconButton(
                            icon: const Icon(
                              Icons.skip_next_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                            onPressed: () =>
                                _currentIndex < hipHopPlaylist.length - 1
                                ? _initAndPlay(_currentIndex + 1)
                                : null,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      StreamBuilder<PositionData>(
                        stream: _positionDataStream,
                        builder: (context, snapshot) {
                          final pos = snapshot.data?.position ?? Duration.zero;
                          final dur = snapshot.data?.duration ?? Duration.zero;
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(1),
                            child: LinearProgressIndicator(
                              value: dur.inMilliseconds > 0
                                  ? pos.inMilliseconds / dur.inMilliseconds
                                  : 0.0,
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.05,
                              ),
                              valueColor: AlwaysStoppedAnimation<Color>(color),
                              minHeight: 2,
                            ),
                          );
                        },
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

  void _openFullPlayer() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, anim, secAnim) => NowPlayingScreen(
          audioPlayer: _audioPlayer,
          playlist: hipHopPlaylist,
          initialIndex: _currentIndex,
          positionDataStream: _positionDataStream,
          accentColor: const Color(0xFFC5A059),
        ),
        transitionsBuilder: (context, anim, secAnim, child) => SlideTransition(
          position: anim.drive(
            Tween(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).chain(CurveTween(curve: Curves.easeOutQuart)),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ==========================================
// FULL PLAYER SCREEN (HIP-HOP PINK THEME)
// ==========================================

class NowPlayingScreen extends StatelessWidget {
  final AudioPlayer audioPlayer;
  final List<HipHopTrack> playlist;
  final int initialIndex;
  final Stream<PositionData> positionDataStream;
  final Color accentColor;

  const NowPlayingScreen({
    super.key,
    required this.audioPlayer,
    required this.playlist,
    required this.initialIndex,
    required this.positionDataStream,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final song = playlist[initialIndex];
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(song.image),
                fit: BoxFit.cover,
              ),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
              child: Container(color: Colors.black.withValues(alpha: 0.7)),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.expand_more,
                          size: 40,
                          color: Colors.white,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text(
                        "BASS BOOSTED MODE",
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                          letterSpacing: 2,
                        ),
                      ),
                      const Icon(Icons.more_vert, color: Colors.white),
                    ],
                  ),
                  const Spacer(),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      song.image,
                      height: 320,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              song.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              song.artist,
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ValueListenableBuilder<List<Map<String, String>>>(
                        valueListenable: LikedSongsManager.likedTracksNotifier,
                        builder: (context, likedTracks, child) {
                          final isLiked = LikedSongsManager.isLiked(song.title);
                          return GestureDetector(
                            onTap: () {
                              LikedSongsManager.addTrack(
                                context,
                                title: song.title,
                                artist: song.artist,
                                image: song.image,
                                audioSource: song.audioSource,
                                isLocal: false,
                              );
                            },
                            child: Icon(
                              isLiked
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_outline_rounded,
                              color: accentColor,
                              size: 28,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // RUNNING LINE (SEEKER)
                  StreamBuilder<PositionData>(
                    stream: positionDataStream,
                    builder: (context, snapshot) {
                      final pos = snapshot.data?.position ?? Duration.zero;
                      final dur = snapshot.data?.duration ?? Duration.zero;
                      return Column(
                        children: [
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 4,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 7,
                              ),
                              activeTrackColor: accentColor,
                              inactiveTrackColor: Colors.white24,
                              thumbColor: Colors.white,
                            ),
                            child: Slider(
                              value: pos.inMilliseconds.toDouble(),
                              max: dur.inMilliseconds.toDouble() > 0
                                  ? dur.inMilliseconds.toDouble()
                                  : 1.0,
                              onChanged: (v) => audioPlayer.seek(
                                Duration(milliseconds: v.toInt()),
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "${pos.inMinutes}:${(pos.inSeconds % 60).toString().padLeft(2, '0')}",
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                "${dur.inMinutes}:${(dur.inSeconds % 60).toString().padLeft(2, '0')}",
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const Icon(Icons.shuffle, color: Colors.white54),
                      const Icon(
                        Icons.skip_previous,
                        color: Colors.white,
                        size: 45,
                      ),
                      _PlayPauseBtn(player: audioPlayer),
                      const Icon(
                        Icons.skip_next,
                        color: Colors.white,
                        size: 45,
                      ),
                      const Icon(Icons.repeat, color: Colors.white54),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- SHARED HELPERS ---

class _PlayPauseBtn extends StatelessWidget {
  final AudioPlayer player;
  const _PlayPauseBtn({required this.player});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: player.playingStream,
      builder: (context, snapshot) {
        final playing = snapshot.data ?? false;
        return GestureDetector(
          onTap: () => playing ? player.pause() : player.play(),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              playing ? Icons.pause : Icons.play_arrow,
              color: Colors.black,
              size: 40,
            ),
          ),
        );
      },
    );
  }
}

class PositionData {
  final Duration position;
  final Duration bufferedPosition;
  final Duration duration;
  PositionData(this.position, this.bufferedPosition, this.duration);
}

class _GoldAnimatedBackground extends StatefulWidget {
  const _GoldAnimatedBackground();
  @override
  State<_GoldAnimatedBackground> createState() =>
      _GoldAnimatedBackgroundState();
}

class _GoldAnimatedBackgroundState extends State<_GoldAnimatedBackground>
    with TickerProviderStateMixin {
  late AnimationController _glowController;
  late AnimationController _particleController;
  final List<_GoldParticle> _particles = List.generate(
    20,
    (index) => _GoldParticle(),
  );

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _glowController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: Container(color: Colors.black)),
        AnimatedBuilder(
          animation: _glowController,
          builder: (context, child) {
            return Stack(
              children: [
                _buildOrb(
                  top: -100 + (30 * _glowController.value),
                  right: -100,
                  color: const Color(0xFFC5A059).withValues(alpha: 0.1),
                  size: 500,
                ),
                _buildOrb(
                  bottom: -150 - (20 * _glowController.value),
                  left: -100,
                  color: const Color(0xFFFFD700).withValues(alpha: 0.08),
                  size: 600,
                ),
              ],
            );
          },
        ),
        AnimatedBuilder(
          animation: _particleController,
          builder: (context, child) {
            return Stack(
              children: _particles.map((p) {
                return Positioned(
                  left: p.x * MediaQuery.of(context).size.width,
                  top:
                      (p.y * MediaQuery.of(context).size.height -
                          (_particleController.value * p.speed * 300)) %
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
        ),
      ],
    );
  }

  Widget _buildOrb({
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

class _GoldParticle {
  final double x = math.Random().nextDouble();
  final double y = math.Random().nextDouble();
  final double size = math.Random().nextDouble() * 3 + 1;
  final double speed = math.Random().nextDouble() * 0.5 + 0.2;
  final double opacity = math.Random().nextDouble() * 0.5 + 0.2;
}
