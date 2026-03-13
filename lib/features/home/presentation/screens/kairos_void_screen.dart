import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';
import 'package:soniq/features/home/presentation/screens/liked_songs_screen.dart';

// --- DATA MODEL ---
class TrackModel {
  final String title;
  final String duration;
  final String audioSource;
  final String image;
  TrackModel({
    required this.title,
    required this.duration,
    required this.audioSource,
    required this.image,
  });
}

// --- MOCK DATA (Elysium / Premium Vibe) ---
final List<TrackModel> elysiumTracks = [
  TrackModel(
    title: 'Vellarathaaram',
    duration: '4:15',
    audioSource: "assets/audio/vellarathaaram_sarvam_maya_nivin_pauly_aju_varghese_justin_vineeth_sreenivasan_akhil.mp3",
    image: "assets/images/organic_flow_album_cover_1773315933935.png",
  ),
  TrackModel(
    title: 'Chiri Thottu',
    duration: '3:45',
    audioSource: "assets/audio/chiri_thottu_sarvam_maya_nivin_pauly_preity_justin_prabhakaran_chinmayi_akhil_sathyan.mp3",
    image: "assets/images/chatha_pacha_album_cover_1773324837959.png",
  ),
  TrackModel(
    title: 'Pularan Neram',
    duration: '4:30',
    audioSource: "assets/audio/pularan_neram_video_song_android_kunjappan_romantic_malayalam_songs_malayalam_love_song_song.mp3",
    image: "assets/images/minnalvala_album_cover_1773315596593.png",
  ),
  TrackModel(
    title: 'Olu',
    duration: '4:10',
    audioSource: "assets/audio/olu_video_song_maniyarayile_ashokan_sid_sriram_sreehari_k_nair_gregory_jacob_onima_kashyap.mp3",
    image: "assets/images/chikni_chameli_album_cover_1773324776197.png",
  ),
  TrackModel(
    title: 'Oru Kathilola',
    duration: '5:02',
    audioSource: "assets/audio/oru_kathilola_njan_video_song_vettam_dileep_bhavna_pani_m_g_sreekumar_sujatha.mp3",
    image: "assets/images/lajjavathiye_album_cover_1773314873796.png",
  ),
  TrackModel(
    title: 'Kondattam',
    duration: '4:55',
    audioSource: "assets/audio/kondattam_video_thudarum_mohanlal_shobana_jakes_bejoy_tharun_moorthy_mrenjith_mg_sreekumar.mp3",
    image: "assets/images/malare_album_cover_1773314856220.png",
  ),
  TrackModel(
    title: 'Aaromal',
    duration: '3:58',
    audioSource: "assets/audio/aaromal_lyrical_video_song_sita_ramam_malayalam_dulquer_mrunal_vishal_hanu_raghavapudi.mp3",
    image: "assets/images/ay_hairathe_album_cover_1773316159886.png",
  ),
  TrackModel(
    title: 'Uyire',
    duration: '5:20',
    audioSource: "assets/audio/uyire_video_song_ft_sid_sriram_gauthamante_radham_neeraj_madhav_ankit_menon_anand_menon_4k.mp3",
    image: "assets/images/oorum_blood_album_cover_1773315267151.png",
  ),
  TrackModel(
    title: 'Kiliye',
    duration: '4:40',
    audioSource: "assets/audio/kiliye_malayalam_arm_tovino_thomas_krithi_shetty_jithin_laal_dhibu_ninan_thomas_magic_frames.mp3",
    image: "assets/images/manikyachirakulla_album_cover_1773314892563.png",
  ),
  TrackModel(
    title: 'Malare',
    duration: '4:35',
    audioSource: "assets/audio/premam_malare_video_song_rajesh_murugesan_vijay_yesudas_nivin_pauly_sai_pallavi.mp3",
    image: "assets/images/malare_album_cover_1773314856220.png",
  ),
];

class KairosVoidScreen extends StatefulWidget {
  const KairosVoidScreen({super.key});

  @override
  State<KairosVoidScreen> createState() => _KairosVoidScreenState();
}

class _KairosVoidScreenState extends State<KairosVoidScreen>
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
        (position, bufferedPosition, duration) => PositionData(
          position,
          bufferedPosition,
          duration ?? Duration.zero,
        ),
      );

  Future<void> _initAndPlay(int index) async {
    setState(() {
      _currentIndex = index;
      _showMiniPlayer = true;
    });
    try {
      final source = elysiumTracks[index].audioSource;
      debugPrint("Attempting to play: $source");
      if (source.startsWith('http')) {
        await _audioPlayer.setUrl(source);
      } else {
        await _audioPlayer.setAsset(source);
      }
      _audioPlayer.play();
    } catch (e) {
      debugPrint("Kairos Playback Error: $e for source: ${elysiumTracks[index].audioSource}");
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
              _buildArtistInfoSection(),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildTrackTile(index),
                    childCount: elysiumTracks.length,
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
                onTap: _openFullPlayer,
                child: _buildMiniPlayer(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSliverHeader() {
    return SliverAppBar(
      expandedHeight: 450,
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
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset("assets/images/echoes_hero_gold.png", fit: BoxFit.cover),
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
          ],
        ),
      ),
    );
  }

  Widget _buildArtistInfoSection() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "KAIROS VOID",
              style: TextStyle(
                color: Colors.white,
                fontSize: 48,
                fontWeight: FontWeight.w900,
                letterSpacing: -2,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFC5A059).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFFC5A059).withOpacity(0.3)),
                  ),
                  child: const Text(
                    "ELYSIUM SPATIAL ENGINE",
                    style: TextStyle(
                      color: Color(0xFFC5A059),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  "10 TRACKS • 48:22",
                  style: TextStyle(
                    color: Colors.white24,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                GestureDetector(
                  onTap: () => _initAndPlay(0),
                  child: _buildActionCircle(Icons.play_arrow_rounded, const Color(0xFFC5A059), true),
                ),
                const SizedBox(width: 15),
                _buildActionCircle(Icons.shuffle_rounded, Colors.white.withOpacity(0.05), false),
                const SizedBox(width: 15),
                ValueListenableBuilder<List<Map<String, String>>>(
                  valueListenable: LikedSongsManager.likedTracksNotifier,
                  builder: (context, likedTracks, child) {
                    final track = elysiumTracks[0];
                    final isLiked = LikedSongsManager.isLiked(track.title);
                    return GestureDetector(
                      onTap: () {
                          LikedSongsManager.addTrack(
                            context,
                            title: track.title,
                            artist: "KAIROS VOID",
                            image: track.image,
                            audioSource: track.audioSource,
                            isLocal: true,
                          );
                      },
                      child: _buildActionCircle(
                          isLiked ? Icons.favorite : Icons.favorite_border, 
                          isLiked ? const Color(0xFFC5A059).withOpacity(0.1) : Colors.white.withOpacity(0.05), 
                          false),
                    );
                  },
                ),
                const Spacer(),
                const Icon(Icons.share_outlined, color: Colors.white54, size: 20),
              ],
            ),
            const SizedBox(height: 30),
            const Divider(color: Colors.white10, height: 1),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCircle(IconData icon, Color color, bool isPrimary) {
    return Container(
      height: 56,
      width: 56,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: isPrimary
            ? [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 2,
                )
              ]
            : null,
      ),
      child: Icon(icon, color: isPrimary ? Colors.black : Colors.white70, size: 28),
    );
  }

  Widget _buildTrackTile(int index) {
    bool isPlaying = _showMiniPlayer && _currentIndex == index;
    final track = elysiumTracks[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isPlaying
                    ? const Color(0xFFC5A059).withOpacity(0.3)
                    : Colors.white.withOpacity(0.05),
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              onTap: () => _initAndPlay(index),
              leading: Text(
                (index + 1).toString().padLeft(2, '0'),
                style: TextStyle(
                  color: isPlaying ? const Color(0xFFC5A059) : Colors.white24,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
              title: Text(
                track.title,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: isPlaying ? FontWeight.w900 : FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              subtitle: const Text(
                "SPATIAL AUDIO • 48kHz / 24-bit",
                style: TextStyle(
                  color: Colors.white24,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              trailing: isPlaying
                  ? const Icon(Icons.graphic_eq_rounded, color: Color(0xFFC5A059))
                  : Text(
                      track.duration,
                      style: const TextStyle(
                        color: Colors.white24,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniPlayer() {
    final track = elysiumTracks[_currentIndex];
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
                        child: Image.asset(track.image, width: 50, height: 50, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              track.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const Text(
                              "KAIROS VOID",
                              style: TextStyle(
                                color: Color(0xFFC5A059),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _PlayPauseBtn(player: _audioPlayer, color: const Color(0xFFC5A059)),
                      const SizedBox(width: 10),
                      IconButton(
                        icon: const Icon(Icons.skip_next_rounded, color: Colors.white70, size: 28),
                        onPressed: () => _currentIndex < elysiumTracks.length - 1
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
                  final pos = snapshot.data?.position ?? Duration.zero;
                  final dur = snapshot.data?.duration ?? Duration.zero;
                  return LinearProgressIndicator(
                    value: dur.inMilliseconds > 0 ? pos.inMilliseconds / dur.inMilliseconds : 0.0,
                    backgroundColor: Colors.white.withOpacity(0.05),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFC5A059)),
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
    Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (context, anim, secAnim) => NowPlayingScreen(
        audioPlayer: _audioPlayer,
        playlist: elysiumTracks,
        initialIndex: _currentIndex,
        positionDataStream: _positionDataStream,
      ),
      transitionsBuilder: (context, anim, secAnim, child) => SlideTransition(
        position: anim.drive(
          Tween(begin: const Offset(0, 1), end: Offset.zero)
              .chain(CurveTween(curve: Curves.easeOutQuart)),
        ),
        child: child,
      ),
    ));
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
              child: _blurCircle(450, const Color(0xFFC5A059).withOpacity(0.08)),
            ),
            Positioned(
              bottom: -50 - (20 * _glowController.value),
              left: -100,
              child: _blurCircle(500, const Color(0xFFFFD700).withOpacity(0.05)),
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
  final List<TrackModel> playlist;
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
    final track = playlist[initialIndex];
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(image: AssetImage(track.image), fit: BoxFit.cover),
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
                        icon: const Icon(Icons.keyboard_arrow_down_rounded,
                            size: 35, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text(
                        "ELYSIUM PLAYER",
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
                        )
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: Image.asset(track.image, height: 320, width: double.infinity, fit: BoxFit.cover),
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
                              track.title,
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
                            const Text(
                              "KAIROS VOID",
                              style: TextStyle(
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
                          final isLiked = LikedSongsManager.isLiked(track.title);
                          return GestureDetector(
                            onTap: () {
                              LikedSongsManager.addTrack(
                                context,
                                title: track.title,
                                artist: "KAIROS VOID",
                                image: track.image,
                                audioSource: track.audioSource,
                                isLocal: true,
                              );
                            },
                            child: Icon(
                              isLiked ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                              color: const Color(0xFFC5A059), 
                              size: 32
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
                      final pos = snapshot.data?.position ?? Duration.zero;
                      final dur = snapshot.data?.duration ?? Duration.zero;
                      return Column(
                        children: [
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 4,
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                              activeTrackColor: const Color(0xFFC5A059),
                              inactiveTrackColor: Colors.white.withOpacity(0.1),
                              thumbColor: Colors.white,
                              overlayColor: const Color(0xFFC5A059).withOpacity(0.2),
                            ),
                            child: Slider(
                              value: pos.inMilliseconds.toDouble(),
                              max: dur.inMilliseconds.toDouble() > 0 ? dur.inMilliseconds.toDouble() : 1.0,
                              onChanged: (v) => audioPlayer.seek(Duration(milliseconds: v.toInt())),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatDuration(pos),
                                style: const TextStyle(color: Colors.white54, fontSize: 12),
                              ),
                              Text(
                                _formatDuration(dur),
                                style: const TextStyle(color: Colors.white54, fontSize: 12),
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
                      const Icon(Icons.shuffle_rounded, color: Colors.white24, size: 22),
                      const Icon(Icons.skip_previous_rounded, color: Colors.white, size: 45),
                      _PlayPauseBtn(player: audioPlayer, size: 85, color: const Color(0xFFC5A059)),
                      const Icon(Icons.skip_next_rounded, color: Colors.white, size: 45),
                      const Icon(Icons.repeat_rounded, color: Colors.white24, size: 22),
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
                )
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