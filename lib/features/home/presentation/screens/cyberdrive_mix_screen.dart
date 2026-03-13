import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';
import 'package:soniq/features/home/presentation/screens/liked_songs_screen.dart';

// --- DATA MODEL ---
class CyberTrack {
  final String title;
  final String artist;
  final String audioSource;
  final String image;
  CyberTrack({
    required this.title,
    required this.artist,
    required this.audioSource,
    required this.image,
  });
}

// --- MOCK DATA (Cyber / Tech / Premium Vibe) ---
final List<CyberTrack> cyberPlaylist = [
  CyberTrack(
    title: "Maine Pyar Kiya",
    artist: "Rish NK, Preity M",
    audioSource:
        "assets/audio/maine_pyar_kiya_welcome_to_mollywood_video_rish_nk_electronic_kili_preity_m_hridhu_haroon.mp3",
    image: "assets/images/organic_flow_album_cover_1773315933935.png",
  ),

  CyberTrack(
    title: "Eyy Banane",
    artist: "Anand Menen, Siju Sunny",
    audioSource:
        "assets/audio/eyy_banane_video_vaazha_vipin_das_anand_menen_electronic_kili_siju_sunny_joemon_jyothir.mp3",
    image: "assets/images/rowdy_baby_album_cover_1773324667359.png",
  ),
  CyberTrack(
    title: "Chatha Pacha",
    artist: "Shankar Siddarth, Fejo",
    audioSource:
        "assets/audio/full_video_chatha_pacha_title_track_shankar_siddharth_mahadevan_fejo_shankar_ehsaan_loy.mp3",
    image: "assets/images/chatha_pacha_album_cover_1773324837959.png",
  ),
  CyberTrack(
    title: "Organic Flow",
    artist: "Aberrant Realities",
    audioSource:
        "assets/audio/aberrantrealities_organic_flow_1015_remastered_485950.mp3",
    image: "assets/images/ilakozhiye_album_cover_1773315918672.png",
  ),
  CyberTrack(
    title: "Blues Ballad",
    artist: "Alec Koff",
    audioSource: "assets/audio/alec_koff_blues_ballad_487408.mp3",
    image: "assets/images/chikni_chameli_album_cover_1773324776197.png",
  ),
  CyberTrack(
    title: "Neural Refresh",
    artist: "Cyber Flow",
    audioSource:
        "assets/audio/agar_tum_sath_ho_emotional_bollywood_song_heart_touching_love_pain.mp3",
    image: "assets/images/ay_hairathe_album_cover_1773316159886.png",
  ),
  CyberTrack(
    title: "Synth Genesis",
    artist: "Neon Architect",
    audioSource:
        "assets/audio/arijit_singh_channa_mereya_lyrical_video_adhm_ranbir_kapoor_anushka_sharma_pritam.mp3",
    image: "assets/images/malare_album_cover_1773314856220.png",
  ),
  CyberTrack(
    title: "Chrome Pulse",
    artist: "Abyssal",
    audioSource:
        "assets/audio/haule_haule_full_song_rab_ne_bana_di_jodi_shah_rukh_khan_anushka_sharma_sukhwinder_singh.mp3",
    image: "assets/images/buttabomma_album_cover_1773324684769.png",
  ),
  CyberTrack(
    title: "Void Echo",
    artist: "Serenity",
    audioSource:
        "assets/audio/tujh_mein_rab_dikhta_hai_song_rab_ne_bana_di_jodi_shah_rukh_khan_anushka_sharma_roop_kumar.mp3",
    image: "assets/images/lajjavathiye_album_cover_1773314873796.png",
  ),
];

class CyberdriveMixScreen extends StatefulWidget {
  const CyberdriveMixScreen({super.key});

  @override
  State<CyberdriveMixScreen> createState() => _CyberdriveMixScreenState();
}

class _CyberdriveMixScreenState extends State<CyberdriveMixScreen>
    with TickerProviderStateMixin {
  late AudioPlayer _audioPlayer;
  late AnimationController _particleController;
  late AnimationController _glowController;
  int _currentIndex = 0;
  bool _showMiniPlayer = false;

  final List<_GoldParticle> _particles = List.generate(
    15,
    (index) => _GoldParticle(),
  );

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _particleController.dispose();
    _glowController.dispose();
    super.dispose();
  }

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
      final source = cyberPlaylist[index].audioSource;
      if (source.startsWith('http')) {
        await _audioPlayer.setUrl(source);
      } else {
        await _audioPlayer.setAsset(source);
      }
      _audioPlayer.play();
    } catch (e) {
      debugPrint("Playback Error: $e");
    }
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
              _buildSliverHeader(),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 25, 20, 10),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => _initAndPlay(0),
                        child: _playlistActionBtn(Icons.play_arrow_rounded, true),
                      ),
                      const SizedBox(width: 15),
                      _playlistActionBtn(Icons.shuffle_rounded, false),
                      const Spacer(),
                      const Icon(
                        Icons.share_outlined,
                        color: Colors.white54,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildTrackTile(index),
                    childCount: cyberPlaylist.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 150)),
            ],
          ),

          if (_showMiniPlayer)
            Positioned(
              bottom: 30,
              left: 15,
              right: 15,
              child: GestureDetector(
                onTap: () => _openFullPlayer(),
                child: _buildMiniPlayer(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSliverHeader() {
    return SliverAppBar(
      expandedHeight: 380,
      pinned: true,
      stretch: true,
      backgroundColor: Colors.black.withOpacity(0.8),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: Colors.white,
          size: 20,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: const Text(
          "CYBERDRIVE MIX",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 14,
            letterSpacing: 4,
          ),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(cyberPlaylist[0].image, fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.2),
                    Colors.black.withOpacity(0.8),
                    Colors.black,
                  ],
                ),
              ),
            ),
            // Subtitle Chip
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFC5A059).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFC5A059).withOpacity(0.3),
                    ),
                  ),
                  child: const Text(
                    "PREMIUM TECH COLLECTION",
                    style: TextStyle(
                      color: Color(0xFFC5A059),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _playlistActionBtn(IconData icon, bool isPrimary) {
    return Container(
      height: 50,
      width: 50,
      decoration: BoxDecoration(
        color: isPrimary
            ? const Color(0xFFC5A059)
            : Colors.white.withOpacity(0.05),
        shape: BoxShape.circle,
        border: isPrimary
            ? null
            : Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: isPrimary
            ? [
                BoxShadow(
                  color: const Color(0xFFC5A059).withOpacity(0.3),
                  blurRadius: 15,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Center(
        child: Icon(
          icon,
          color: isPrimary ? Colors.black : Colors.white,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildTrackTile(int index) {
    bool isPlaying = _showMiniPlayer && _currentIndex == index;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isPlaying
                    ? const Color(0xFFC5A059).withOpacity(0.3)
                    : Colors.white.withOpacity(0.05),
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 8,
              ),
              onTap: () => _initAndPlay(index),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  cyberPlaylist[index].image,
                  width: 45,
                  height: 45,
                  fit: BoxFit.cover,
                ),
              ),
              title: Text(
                cyberPlaylist[index].title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                cyberPlaylist[index].artist.toUpperCase(),
                style: TextStyle(
                  color: isPlaying ? const Color(0xFFC5A059) : Colors.white24,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              trailing: ValueListenableBuilder<List<Map<String, String>>>(
                valueListenable: LikedSongsManager.likedTracksNotifier,
                builder: (context, likedTracks, child) {
                  final track = cyberPlaylist[index];
                  final isLiked = LikedSongsManager.isLiked(track.title);
                  return GestureDetector(
                    onTap: () {
                      LikedSongsManager.addTrack(
                        context,
                        title: track.title,
                        artist: track.artist,
                        image: track.image,
                        audioSource: track.audioSource,
                        isLocal: true,
                      );
                    },
                    child: Icon(
                      isPlaying
                          ? Icons.equalizer_rounded
                          : (isLiked ? Icons.favorite : Icons.favorite_border),
                      color: (isPlaying || isLiked)
                          ? const Color(0xFFC5A059)
                          : Colors.white24,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniPlayer() {
    final currentSong = cyberPlaylist[_currentIndex];
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          height: 85,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFC5A059).withOpacity(0.1)),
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
                        child: Image.asset(
                          currentSong.image,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentSong.title,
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
                              currentSong.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.4),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _PlayPauseBtn(
                        player: _audioPlayer,
                        color: const Color(0xFFC5A059),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        icon: const Icon(
                          Icons.skip_next_rounded,
                          color: Colors.white70,
                          size: 28,
                        ),
                        onPressed: () =>
                            _currentIndex < cyberPlaylist.length - 1
                            ? _initAndPlay(_currentIndex + 1)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              StreamBuilder<PositionData>(
                stream: _positionDataStream,
                builder: (context, snapshot) {
                  final position = snapshot.data?.position ?? Duration.zero;
                  final total = snapshot.data?.duration ?? Duration.zero;
                  return LinearProgressIndicator(
                    value: total.inMilliseconds > 0
                        ? position.inMilliseconds / total.inMilliseconds
                        : 0.0,
                    backgroundColor: Colors.white.withOpacity(0.05),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFFC5A059),
                    ),
                    minHeight: 2,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openFullPlayer() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            NowPlayingScreen(
              audioPlayer: _audioPlayer,
              playlist: cyberPlaylist,
              initialIndex: _currentIndex,
              positionDataStream: _positionDataStream,
            ),
        transitionsBuilder: (context, anim, secondAnim, child) =>
            SlideTransition(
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

// --- FULL SCREEN PLAYER ---
class NowPlayingScreen extends StatelessWidget {
  final AudioPlayer audioPlayer;
  final List<CyberTrack> playlist;
  final int initialIndex;
  final Stream<PositionData> positionDataStream;

  const NowPlayingScreen({
    super.key,
    required this.audioPlayer,
    required this.playlist,
    required this.initialIndex,
    required this.positionDataStream,
  });

  @override
  Widget build(BuildContext context) {
    final song = playlist[initialIndex];
    return Scaffold(
      backgroundColor: Colors.black,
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
              filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(color: Colors.black.withOpacity(0.7)),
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
                          Icons.keyboard_arrow_down_rounded,
                          size: 35,
                          color: Colors.white,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text(
                        "NOW PLAYING",
                        style: TextStyle(
                          color: Color(0xFFC5A059),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                      const Icon(Icons.more_horiz_rounded, color: Colors.white),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 40,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: Image.asset(
                        song.image,
                        height: 320,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 45),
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
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              song.artist.toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFFC5A059),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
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
                                isLocal: true,
                              );
                            },
                            child: Icon(
                              isLiked
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_outline_rounded,
                              color: const Color(0xFFC5A059),
                              size: 32,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  StreamBuilder<PositionData>(
                    stream: positionDataStream,
                    builder: (context, snapshot) {
                      final position = snapshot.data?.position ?? Duration.zero;
                      final total = snapshot.data?.duration ?? Duration.zero;
                      return Column(
                        children: [
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 4,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 6,
                              ),
                              activeTrackColor: const Color(0xFFC5A059),
                              inactiveTrackColor: Colors.white.withOpacity(0.1),
                              thumbColor: Colors.white,
                              overlayColor: const Color(
                                0xFFC5A059,
                              ).withOpacity(0.2),
                            ),
                            child: Slider(
                              value: position.inMilliseconds.toDouble(),
                              max: total.inMilliseconds.toDouble() > 0
                                  ? total.inMilliseconds.toDouble()
                                  : 1.0,
                              onChanged: (val) => audioPlayer.seek(
                                Duration(milliseconds: val.toInt()),
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatDuration(position),
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                _formatDuration(total),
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
                      const Icon(
                        Icons.shuffle_rounded,
                        color: Colors.white24,
                        size: 22,
                      ),
                      const Icon(
                        Icons.skip_previous_rounded,
                        color: Colors.white,
                        size: 45,
                      ),
                      _PlayPauseBtn(
                        player: audioPlayer,
                        size: 85,
                        color: const Color(0xFFC5A059),
                      ),
                      const Icon(
                        Icons.skip_next_rounded,
                        color: Colors.white,
                        size: 45,
                      ),
                      const Icon(
                        Icons.repeat_rounded,
                        color: Colors.white24,
                        size: 22,
                      ),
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

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString();
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }
}

class _PlayPauseBtn extends StatelessWidget {
  final AudioPlayer player;
  final double size;
  final Color? color;
  const _PlayPauseBtn({required this.player, this.size = 45, this.color});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: player.playingStream,
      builder: (context, snapshot) {
        final playing = snapshot.data ?? false;
        return GestureDetector(
          onTap: () => playing ? player.pause() : player.play(),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (color ?? Colors.white).withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(
              playing ? Icons.pause_circle_filled : Icons.play_circle_filled,
              color: color ?? Colors.white,
              size: size,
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

class _GoldParticle {
  double x = math.Random().nextDouble();
  double y = math.Random().nextDouble();
  double size = math.Random().nextDouble() * 2 + 1;
  double speed = math.Random().nextDouble() * 0.3 + 0.1;
  double opacity = math.Random().nextDouble() * 0.4 + 0.1;
}
