import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';
import 'package:soniq/core/theme/app_colors.dart';
import 'package:soniq/features/home/presentation/screens/liked_songs_screen.dart';

// --- DATA MODEL ---
class ElectronicTrack {
  final String title;
  final String artist;
  final String audioSource;
  final String image;
  ElectronicTrack({required this.title, required this.artist, required this.audioSource, required this.image});
}

// --- MOCK DATA ---
final List<ElectronicTrack> electronicPlaylist = [
  ElectronicTrack(
    title: "Organic Flow",
    artist: "Aberrant Realities",
    audioSource: "assets/audio/aberrantrealities_organic_flow_1015_remastered_485950.mp3",
    image: "assets/images/organic_flow_album_cover_1773315933935.png",
  ),
  ElectronicTrack(
    title: "Athinthom",
    artist: "S.P. Balasubrahmanyam",
    audioSource: "assets/audio/athinthom_video_song_chandramukhi_movie_songs_4k_full_hd_rajinikanth_sp_balasubrahmanyam.mp3",
    image: "assets/images/vector_drift_art_1773250068282.png",
  ),
  ElectronicTrack(
    title: "Nee Singam Dhan",
    artist: "A.R. Rahman",
    audioSource: "assets/audio/pathu_thala_nee_singam_dhan_video_silambarasan_tr_a_r_rahman_gautham_karthik.mp3",
    image: "assets/images/circuit_track_art_1773249996112.png",
  ),
  ElectronicTrack(
    title: "Illuminati",
    artist: "Sushin Shyam, Dabzee",
    audioSource: "assets/audio/illuminati_music_video_sushin_shyam_dabzee_vinayak_sasikumar_think_originals.mp3",
    image: "assets/images/cyber_electric_hero_1773249975546.png",
  ),
  ElectronicTrack(
    title: "Neeye Punchiri",
    artist: "Jakes Bejoy",
    audioSource: "assets/audio/neeye_punchiri_video_song_lokah_hanan_sha_jakes_bejoy_kalyani_naslen_dominic_nimish.mp3",
    image: "assets/images/core_engine_art_1773250136638.png",
  ),
];

class ElectronicScreen extends StatefulWidget {
  const ElectronicScreen({super.key});

  @override
  State<ElectronicScreen> createState() => _ElectronicScreenState();
}

class _ElectronicScreenState extends State<ElectronicScreen> {
  late AudioPlayer _audioPlayer;
  int _currentIndex = 0;
  bool _showMiniPlayer = false;
  final Color cyberCyan = AppColors.synthwaveBlue;
  final Color premiumPurple = AppColors.primaryPurple;
  final Color darkElectric = AppColors.background;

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

  // --- STREAM FOR RUNNING LINE ---
  Stream<PositionData> get _positionDataStream =>
      Rx.combineLatest3<Duration, Duration, Duration?, PositionData>(
          _audioPlayer.positionStream,
          _audioPlayer.bufferedPositionStream,
          _audioPlayer.durationStream,
          (position, bufferedPosition, duration) => PositionData(
              position, bufferedPosition, duration ?? Duration.zero));

  Future<void> _initAndPlay(int index) async {
    setState(() {
      _currentIndex = index;
      _showMiniPlayer = true;
    });
    try {
      final source = electronicPlaylist[index].audioSource;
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
          const _AnimatedBackground(),
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildHeader("ELECTRONIC", cyberCyan),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Text(
                    "High-voltage synthetic soundscapes and pulsating rhythms.",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 14,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _trackItemLoader(index),
                  childCount: electronicPlaylist.length,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 150)),
            ],
          ),

          // --- MINI PLAYER ---
          if (_showMiniPlayer)
            Positioned(
              bottom: 30, left: 15, right: 15,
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
          child: Opacity(
            opacity: value,
            child: _buildTrackTile(index),
          ),
        );
      },
    );
  }

  Widget _buildHeader(String title, Color color) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(seconds: 1),
      curve: Curves.easeOutQuart,
      builder: (context, value, child) {
        return SliverAppBar(
          expandedHeight: 350 * value,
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
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 16),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          flexibleSpace: FlexibleSpaceBar(
            centerTitle: true,
            titlePadding: const EdgeInsets.only(bottom: 16),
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
                ShaderMask(
                  shaderCallback: (rect) {
                    return const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.black, Colors.transparent, Colors.transparent, Colors.black],
                      stops: [0.0, 0.2, 0.6, 1.0],
                    ).createShader(rect);
                  },
                  blendMode: BlendMode.dstIn,
                  child: Image.asset(
                    "assets/images/organic_flow_album_cover_1773315933935.png",
                    fit: BoxFit.cover,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        premiumPurple.withValues(alpha: 0.3),
                        Colors.transparent,
                        darkElectric.withValues(alpha: 0.8),
                        darkElectric,
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 110,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: color.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          "PREMIUM SPATIAL AUDIO",
                          style: TextStyle(
                            color: cyberCyan,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 3,
                            shadows: [Shadow(color: cyberCyan.withValues(alpha: 0.5), blurRadius: 10)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTrackTile(int index) {
    bool isPlaying = _showMiniPlayer && _currentIndex == index;
    final track = electronicPlaylist[index];
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      height: 90,
      child: Stack(
        children: [
          // Glowing border effect
          if (isPlaying)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: cyberCyan.withValues(alpha: 0.3),
                      blurRadius: 15,
                      spreadRadius: -2,
                    ),
                  ],
                ),
              ),
            ),
          
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: isPlaying ? cyberCyan.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.03),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isPlaying ? cyberCyan.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.08),
                    width: 1.5,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _initAndPlay(index),
                    borderRadius: BorderRadius.circular(24),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          // Index Number
                          SizedBox(
                            width: 30,
                            child: Text(
                              (index + 1).toString().padLeft(2, '0'),
                              style: TextStyle(
                                color: isPlaying ? cyberCyan : Colors.white30,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          
                          // Track Art
                          Stack(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.4),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.asset(
                                    track.image,
                                    width: 66,
                                    height: 66,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      width: 66,
                                      height: 66,
                                      color: Colors.white10,
                                      child: Icon(Icons.music_note, color: cyberCyan.withValues(alpha: 0.5)),
                                    ),
                                  ),
                                ),
                              ),
                              if (isPlaying)
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.4),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Center(
                                      child: TweenAnimationBuilder<double>(
                                        tween: Tween(begin: 0.0, end: 1.0),
                                        duration: const Duration(milliseconds: 500),
                                        builder: (context, value, child) {
                                          return Icon(Icons.equalizer_rounded, color: cyberCyan, size: 28 * value);
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          
                          const SizedBox(width: 16),
                          
                          // Track Details
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  track.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: isPlaying ? cyberCyan : Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.flash_on_rounded, color: isPlaying ? cyberCyan : Colors.white30, size: 10),
                                    const SizedBox(width: 4),
                                    Text(
                                      track.artist.toUpperCase(),
                                      style: TextStyle(
                                        color: isPlaying ? cyberCyan.withValues(alpha: 0.7) : Colors.white38,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          
                          // Favorite Action
                          ValueListenableBuilder<List<Map<String, String>>>(
                            valueListenable: LikedSongsManager.likedTracksNotifier,
                            builder: (context, likedTracks, child) {
                              final isLiked = LikedSongsManager.isLiked(track.title);
                              return IconButton(
                                icon: Icon(
                                  isLiked ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                                  color: isLiked ? cyberCyan : Colors.white24,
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
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniPlayer() {
    final song = electronicPlaylist[_currentIndex];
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
                  color: cyberCyan.withValues(alpha: 0.2),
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
                    border: Border.all(color: cyberCyan.withValues(alpha: 0.2), width: 1),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(song.image, width: 48, height: 48, fit: BoxFit.cover),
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
                                  "NEON ENGINE ACTIVE",
                                  style: TextStyle(
                                    color: cyberCyan,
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
                            icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 28),
                            onPressed: () => _currentIndex < electronicPlaylist.length - 1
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
                              value: dur.inMilliseconds > 0 ? pos.inMilliseconds / dur.inMilliseconds : 0.0,
                              backgroundColor: Colors.white.withValues(alpha: 0.05),
                              valueColor: AlwaysStoppedAnimation<Color>(cyberCyan),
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
    Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (context, anim, secAnim) => NowPlayingScreen(
        audioPlayer: _audioPlayer,
        playlist: electronicPlaylist,
        initialIndex: _currentIndex,
        positionDataStream: _positionDataStream,
        accentColor: cyberCyan,
      ),
      transitionsBuilder: (context, anim, secAnim, child) => SlideTransition(
        position: anim.drive(Tween(begin: const Offset(0, 1), end: Offset.zero).chain(CurveTween(curve: Curves.easeOutQuart))),
        child: child,
      ),
    ));
  }
}

// ==========================================
// FULL PLAYER (ELECTRONIC BLUE THEME)
// ==========================================

class NowPlayingScreen extends StatelessWidget {
  final AudioPlayer audioPlayer;
  final List<ElectronicTrack> playlist;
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
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Image with heavy blur
          Positioned.fill(
            child: ShaderMask(
              shaderCallback: (rect) => LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black.withValues(alpha: 0.8), Colors.black],
              ).createShader(rect),
              blendMode: BlendMode.darken,
              child: Image.asset(song.image, fit: BoxFit.cover),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(color: Colors.black.withValues(alpha: 0.3)),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                children: [
                  _buildTopBar(context),
                  const Spacer(),
                  _buildArtCard(song),
                  const Spacer(),
                  _buildTrackInfo(song),
                  const SizedBox(height: 30),
                  _buildSeeker(),
                  const SizedBox(height: 40),
                  _buildMainControls(),
                  const Spacer(),
                  _buildBottomActions(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.expand_more_rounded, size: 32, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        Column(
          children: [
            Text(
              "PLAYING FROM PLAYLIST",
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
            const Text(
              "Cyber-Electric",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildArtCard(ElectronicTrack song) {
    return Container(
      height: 340,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.2),
            blurRadius: 40,
            spreadRadius: 5,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Image.asset(song.image, fit: BoxFit.cover),
      ),
    );
  }

  Widget _buildTrackInfo(ElectronicTrack song) {
    return Row(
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
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                song.artist.toUpperCase(),
                style: TextStyle(
                  color: accentColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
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
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isLiked ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                  color: isLiked ? accentColor : Colors.white24,
                  size: 26,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSeeker() {
    return StreamBuilder<PositionData>(
      stream: positionDataStream,
      builder: (context, snapshot) {
        final pos = snapshot.data?.position ?? Duration.zero;
        final dur = snapshot.data?.duration ?? Duration.zero;
        return Column(
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 0),
                overlayShape: SliderComponentShape.noOverlay,
                activeTrackColor: accentColor,
                inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
              ),
              child: Slider(
                value: pos.inMilliseconds.toDouble(),
                max: dur.inMilliseconds.toDouble() > 0 ? dur.inMilliseconds.toDouble() : 1.0,
                onChanged: (v) => audioPlayer.seek(Duration(milliseconds: v.toInt())),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDuration(pos),
                  style: const TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold),
                ),
                Text(
                  _formatDuration(dur),
                  style: const TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildMainControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Icon(Icons.shuffle_rounded, color: Colors.white38, size: 24),
        const Icon(Icons.skip_previous_rounded, color: Colors.white, size: 42),
        _BigPlayPauseBtn(player: audioPlayer, color: accentColor),
        const Icon(Icons.skip_next_rounded, color: Colors.white, size: 42),
        const Icon(Icons.repeat_one_rounded, color: Colors.white38, size: 24),
      ],
    );
  }

  Widget _buildBottomActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.bluetooth_audio_rounded, color: accentColor.withValues(alpha: 0.6), size: 16),
        const SizedBox(width: 8),
        Text(
          "AIRSONIC PRO ACTIVE",
          style: TextStyle(
            color: accentColor.withValues(alpha: 0.6),
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes;
    final seconds = d.inSeconds % 60;
    return "$minutes:${seconds.toString().padLeft(2, '0')}";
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
        return IconButton(
          icon: Icon(playing ? Icons.pause : Icons.play_arrow, color: Colors.white),
          onPressed: () => playing ? player.pause() : player.play(),
        );
      },
    );
  }
}

class _BigPlayPauseBtn extends StatelessWidget {
  final AudioPlayer player;
  final Color color;
  const _BigPlayPauseBtn({required this.player, required this.color});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: player.playingStream,
      builder: (context, snapshot) {
        final playing = snapshot.data ?? false;
        return GestureDetector(
          onTap: () => playing ? player.pause() : player.play(),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(
              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.black,
              size: 38,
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
class _AnimatedBackground extends StatefulWidget {
  const _AnimatedBackground();
  @override
  State<_AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<_AnimatedBackground> with TickerProviderStateMixin {
  late AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 15))..repeat();
  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: Container(color: Colors.black)),
        _buildOrb(top: -100, left: -100, color: const Color(0xFF00FFFF).withValues(alpha: 0.15), size: 500),
        _buildOrb(bottom: -150, right: -100, color: const Color(0xFF9D00FF).withValues(alpha: 0.1), size: 600),
        _buildOrb(top: 300, right: -200, color: Colors.blueAccent.withValues(alpha: 0.08), size: 550),
      ],
    );
  }

  Widget _buildOrb({double? top, double? left, double? right, double? bottom, required Color color, required double size}) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final value = _controller.value;
        final offset = 40 * math.sin(value * 2 * math.pi);
        return Positioned(
          top: top != null ? top + offset : null,
          left: left != null ? left + offset : null,
          right: right != null ? right + offset : null,
          bottom: bottom != null ? bottom + offset : null,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [color, Colors.transparent],
              ),
            ),
          ),
        );
      },
    );
  }
}
