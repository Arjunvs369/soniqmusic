import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';
import 'package:soniq/features/home/presentation/screens/liked_songs_screen.dart';

// --- DATA MODEL ---
class LoFiTrack {
  final String title;
  final String artist;
  final String audioSource;
  final String image;
  LoFiTrack({required this.title, required this.artist, required this.audioSource, required this.image});
}

// --- MOCK DATA (Chill / Study / Lo-Fi Theme) ---
final List<LoFiTrack> lofiPlaylist = [
  LoFiTrack(
    title: "Ilakozhiye",
    artist: "Arjun Ashokan",
    audioSource: "assets/audio/ilakozhiye_thalavara_arjun_ashokan_revathy_mahesh_narayanan_akhil_anilkumar_electronic_kili.mp3",
    image: "assets/images/ilakozhiye_album_cover_1773315918672.png",
  ),
  LoFiTrack(
    title: "Sahibaa",
    artist: "Hariharan",
    audioSource: "assets/audio/sahibaa_lyrical_video_song_anarkali_prithviraj_priyal_gor_hariharan.mp3",
    image: "assets/images/home_wide_synth.png",
  ),
  LoFiTrack(
    title: "Pavizha Mazha",
    artist: "K.S. Harisankar",
    audioSource: "assets/audio/pavizha_mazha_athiran_video_fahad_faasil_sai_pallavi_vivek_k_s_harisankar_p_s_jayhari.mp3",
    image: "assets/images/home_wide_lounge.png",
  ),
  LoFiTrack(
    title: "Madhu Pakaroo",
    artist: "Amrit Ramnath",
    audioSource: "assets/audio/madhu_pakaroo_varshangalkku_shesham_pranav_amrit_ramnath_vineeth_visakh_merryland_cinemas.mp3",
    image: "assets/images/home_artist_hero.png",
  ),
  LoFiTrack(
    title: "Meghame",
    artist: "Aashaan",
    audioSource: "assets/audio/kunjikkavil_meghame_from_aashaan.mp3",
    image: "assets/images/home_recent_mic.png",
  ),
  LoFiTrack(
    title: "Olu",
    artist: "Sid Sriram",
    audioSource: "assets/audio/olu_video_song_maniyarayile_ashokan_sid_sriram_sreehari_k_nair_gregory_jacob_onima_kashyap.mp3",
    image: "assets/images/home_recent_guitar.png",
  ),
];

class LoFiScreen extends StatefulWidget {
  const LoFiScreen({super.key});

  @override
  State<LoFiScreen> createState() => _LoFiScreenState();
}

class _LoFiScreenState extends State<LoFiScreen> {
  late AudioPlayer _audioPlayer;
  int _currentIndex = 0;
  bool _showMiniPlayer = false;
  final Color lofiOrange = Colors.orange;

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

  // --- STREAM FOR REAL-TIME PROGRESS LINE ---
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
      final source = lofiPlaylist[index].audioSource;
      if (source.startsWith('http')) {
        await _audioPlayer.setUrl(source);
      } else {
        await _audioPlayer.setAsset(source);
      }
      _audioPlayer.play();
    } catch (e) {
      debugPrint("Lo-Fi Playback Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0D0B), // Warm dark brown tint
      body: Stack(
        children: [
          const _LofiAnimatedBackground(),
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildHeader("LO-FI", lofiOrange),
              _buildChillIntro(),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _trackItemLoader(index),
                  childCount: lofiPlaylist.length,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),

          // --- ORANGE MINI PLAYER ---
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
            child: _buildLoFiTrackTile(index),
          ),
        );
      },
    );
  }

  Widget _buildHeader(String title, Color color) {
    return SliverAppBar(
      expandedHeight: 300, pinned: true, stretch: true,
      backgroundColor: Colors.transparent, surfaceTintColor: Colors.transparent,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.4), shape: BoxShape.circle),
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 16),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w900, letterSpacing: 5, fontSize: 18, 
          shadows: [Shadow(color: color.withValues(alpha: 0.8), blurRadius: 15)])),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(lofiPlaylist[0].image, fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, const Color(0xFF0F0D0B).withValues(alpha: 0.8), const Color(0xFF0F0D0B)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChillIntro() {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("CHILL & STUDY", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5)),
            SizedBox(height: 10),
            Text("Soft melodies and ambient beats for your focus time.", 
              style: TextStyle(color: Colors.white70, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildLoFiTrackTile(int index) {
    bool isPlaying = _showMiniPlayer && _currentIndex == index;
    final track = lofiPlaylist[index];
    final color = isPlaying ? Colors.amber : lofiOrange;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isPlaying ? color.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isPlaying ? color.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.05), width: 1),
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
                ClipRRect(borderRadius: BorderRadius.circular(10), child: _buildImage(track.image, 50, 50)),
                if (isPlaying)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(10)),
                      child: Center(child: Icon(Icons.graphic_eq, color: color, size: 24)),
                    ),
                  ),
              ],
            ),
            title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(color: isPlaying ? color : Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
            subtitle: Text(track.artist.toUpperCase(), 
              style: TextStyle(color: isPlaying ? color.withValues(alpha: 0.6) : Colors.white38, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
            trailing: ValueListenableBuilder<List<Map<String, String>>>(
              valueListenable: LikedSongsManager.likedTracksNotifier,
              builder: (context, likedTracks, child) {
                final isLiked = LikedSongsManager.isLiked(track.title);
                return IconButton(
                  icon: Icon(isLiked ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                    color: isLiked ? color : Colors.white24, size: 22),
                  onPressed: () {
                    LikedSongsManager.addTrack(context, title: track.title, artist: track.artist, image: track.image, audioSource: track.audioSource, isLocal: false);
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage(String path, double width, double height) {
    if (path.startsWith('http')) {
      return Image.network(path, width: width, height: height, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(width: width, height: height, color: Colors.grey.withValues(alpha: 0.2)));
    } else {
      return Image.asset(path, width: width, height: height, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(width: width, height: height, color: Colors.grey.withValues(alpha: 0.2)));
    }
  }

  Widget _buildMiniPlayer() {
    final song = lofiPlaylist[_currentIndex];
    final color = Colors.amber;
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
                BoxShadow(color: color.withValues(alpha: 0.15), blurRadius: 40, spreadRadius: -5),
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
                    border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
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
                              child: _buildImage(song.image, 48, 48),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 0.5)),
                                const SizedBox(height: 2),
                                Text("COZY VIBES ACTIVE", maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                              ],
                            ),
                          ),
                          _PlayPauseBtn(player: _audioPlayer),
                          IconButton(icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 28),
                            onPressed: () => _currentIndex < lofiPlaylist.length - 1 ? _initAndPlay(_currentIndex + 1) : null),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // RUNNING LINE (SEEKER)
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
    Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (context, anim, secAnim) => NowPlayingScreen(
        audioPlayer: _audioPlayer,
        playlist: lofiPlaylist,
        initialIndex: _currentIndex,
        positionDataStream: _positionDataStream,
        accentColor: lofiOrange,
      ),
      transitionsBuilder: (context, anim, secAnim, child) => SlideTransition(
        position: anim.drive(Tween(begin: const Offset(0, 1), end: Offset.zero).chain(CurveTween(curve: Curves.easeOutQuart))),
        child: child,
      ),
    ));
  }
}

// ==========================================
// FULL PLAYER SCREEN (LO-FI ORANGE THEME)
// ==========================================

class NowPlayingScreen extends StatelessWidget {
  final AudioPlayer audioPlayer;
  final List<LoFiTrack> playlist;
  final int initialIndex;
  final Stream<PositionData> positionDataStream;
  final Color accentColor;

  const NowPlayingScreen({super.key, required this.audioPlayer, required this.playlist, required this.initialIndex, required this.positionDataStream, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    final song = playlist[initialIndex];
    
    Widget buildImage() {
      if (song.image.startsWith('http')) {
        return Image.network(song.image, height: 320, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(color: Colors.grey.withValues(alpha: 0.2)));
      } else {
        return Image.asset(song.image, height: 320, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(color: Colors.grey.withValues(alpha: 0.2)));
      }
    }

    Widget buildBgImage() {
      if (song.image.startsWith('http')) {
        return Container(
          decoration: BoxDecoration(image: DecorationImage(image: NetworkImage(song.image), fit: BoxFit.cover)),
          child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30), child: Container(color: Colors.black.withValues(alpha: 0.7))),
        );
      } else {
        return Container(
          decoration: BoxDecoration(image: DecorationImage(image: AssetImage(song.image), fit: BoxFit.cover)),
          child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30), child: Container(color: Colors.black.withValues(alpha: 0.7))),
        );
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F0D0B),
      body: Stack(
        children: [
          buildBgImage(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [IconButton(icon: const Icon(Icons.expand_more, size: 40, color: Colors.white), onPressed: () => Navigator.pop(context)), const Text("BREATHE IN, BREATHE OUT", style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 2)), const Icon(Icons.more_vert, color: Colors.white)]),
                  const Spacer(),
                  ClipRRect(borderRadius: BorderRadius.circular(20), child: buildImage()),
                  const SizedBox(height: 40),
                  Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)), Text(song.artist, style: const TextStyle(color: Colors.white54, fontSize: 16))])),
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
                            isLiked ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                            color: accentColor, 
                            size: 28
                          ),
                        );
                      },
                    ),
                  ]),
                  const SizedBox(height: 30),
                  
                  // INTERACTIVE RUNNING LINE (SEEKER)
                  StreamBuilder<PositionData>(
                    stream: positionDataStream,
                    builder: (context, snapshot) {
                      final pos = snapshot.data?.position ?? Duration.zero;
                      final dur = snapshot.data?.duration ?? Duration.zero;
                      return Column(
                        children: [
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(trackHeight: 4, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7), activeTrackColor: accentColor, inactiveTrackColor: Colors.white24, thumbColor: Colors.white),
                            child: Slider(
                              value: pos.inMilliseconds.toDouble(),
                              max: dur.inMilliseconds.toDouble() > 0 ? dur.inMilliseconds.toDouble() : 1.0,
                              onChanged: (v) => audioPlayer.seek(Duration(milliseconds: v.toInt())),
                            ),
                          ),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Text("${pos.inMinutes}:${(pos.inSeconds % 60).toString().padLeft(2, '0')}", style: const TextStyle(color: Colors.white54, fontSize: 12)),
                            Text("${dur.inMinutes}:${(dur.inSeconds % 60).toString().padLeft(2, '0')}", style: const TextStyle(color: Colors.white54, fontSize: 12)),
                          ]),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                    const Icon(Icons.shuffle, color: Colors.white54),
                    const Icon(Icons.skip_previous, color: Colors.white, size: 45),
                    _PlayPauseBtn(player: audioPlayer),
                    const Icon(Icons.skip_next, color: Colors.white, size: 45),
                    const Icon(Icons.repeat, color: Colors.white54),
                  ]),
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
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: Icon(playing ? Icons.pause : Icons.play_arrow, color: Colors.black, size: 40),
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
class _LofiAnimatedBackground extends StatefulWidget {
  const _LofiAnimatedBackground();
  @override
  State<_LofiAnimatedBackground> createState() => _LofiAnimatedBackgroundState();
}

class _LofiAnimatedBackgroundState extends State<_LofiAnimatedBackground> with TickerProviderStateMixin {
  late AnimationController _glowController;
  late AnimationController _dustController;
  final List<_DustParticle> _particles = List.generate(30, (index) => _DustParticle());

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat(reverse: true);
    _dustController = AnimationController(vsync: this, duration: const Duration(seconds: 15))..repeat();
  }

  @override
  void dispose() {
    _glowController.dispose();
    _dustController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: Container(color: const Color(0xFF140D0A))),
        AnimatedBuilder(
          animation: _glowController,
          builder: (context, child) {
            return Stack(
              children: [
                _buildOrb(top: -100 + (20 * _glowController.value), right: -50, color: Colors.orange.withValues(alpha: 0.15), size: 500),
                _buildOrb(bottom: -150 - (20 * _glowController.value), left: -100, color: Colors.deepOrange.withValues(alpha: 0.1), size: 600),
              ],
            );
          },
        ),
        AnimatedBuilder(
          animation: _dustController,
          builder: (context, child) {
            return Stack(
              children: _particles.map((p) {
                return Positioned(
                  left: (p.x * MediaQuery.of(context).size.width + (_dustController.value * 50 * p.drift)) % MediaQuery.of(context).size.width,
                  top: (p.y * MediaQuery.of(context).size.height + (_dustController.value * p.speed * 200)) % MediaQuery.of(context).size.height,
                  child: Opacity(
                    opacity: p.opacity * (0.5 + 0.5 * math.sin(_dustController.value * math.pi * 2 + p.x * 10)),
                    child: Container(
                      width: p.size,
                      height: p.size,
                      decoration: const BoxDecoration(color: Color(0xFFFFD180), shape: BoxShape.circle),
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

  Widget _buildOrb({double? top, double? left, double? right, double? bottom, required Color color, required double size}) {
    return Positioned(
      top: top, left: left, right: right, bottom: bottom,
      child: Container(
        width: size, height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [color, Colors.transparent])),
      ),
    );
  }
}

class _DustParticle {
  final double x = math.Random().nextDouble();
  final double y = math.Random().nextDouble();
  final double size = math.Random().nextDouble() * 2 + 0.5;
  final double speed = math.Random().nextDouble() * 0.4 + 0.1;
  final double drift = math.Random().nextDouble() * 2 - 1;
  final double opacity = math.Random().nextDouble() * 0.4 + 0.1;
}
