import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';
import 'package:soniq/features/home/presentation/screens/liked_songs_screen.dart';

// --- DATA MODEL ---
class RockTrack {
  final String title;
  final String artist;
  final String audioSource;
  final String image;
  RockTrack({required this.title, required this.artist, required this.audioSource, required this.image});
}

// --- MOCK DATA (Hard Rock / Indigo Theme) ---
final List<RockTrack> rockPlaylist = [
  RockTrack(
    title: "Andangkaka Kondakari",
    artist: "Harris Jayaraj, Vikram",
    audioSource: "assets/audio/andangkaka_kondakari_8k_video_song_anniyan_vikram_harris_jayaraj.mp3",
    image: "assets/images/chammak_challo_album_cover_1773324757156.png",
  ),
  RockTrack(
    title: "Thakilu Pukilu",
    artist: "M.G. Sreekumar, Sujatha",
    audioSource: "assets/audio/thakilu_pukilu_video_song_4k_remastered_ravanaprabhu_mohanlal_mg_sreekumar_sujatha_mohan.mp3",
    image: "assets/images/oorum_blood_album_cover_1773315267151.png",
  ),
  RockTrack(
    title: "Pottala Muttaye",
    artist: "Santhosh Narayanan",
    audioSource: "assets/audio/pottala_muttaye_thalaivan_thalaivii_vijay_sethupathi_nithya_menen_pandiraaj_santhosh_narayanan.mp3",
    image: "assets/images/monica_album_cover_1773324721285.png",
  ),
  RockTrack(
    title: "Bha Bha Ba",
    artist: "Shaan Rahman, M.G. Sreekumar",
    audioSource: "assets/audio/bha_bha_ba_azhinjattam_video_song_mohanlal_dilieep_shaan_rahman_mg_sreekumar_vineeth.mp3",
    image: "assets/images/man Manikya_chirakulla_album_cover_1773314892563.png",
  ),
  RockTrack(
    title: "Oru Kathilola Njan",
    artist: "M.G. Sreekumar, Sujatha",
    audioSource: "assets/audio/oru_kathilola_njan_video_song_vettam_dileep_bhavna_pani_m_g_sreekumar_sujatha.mp3",
    image: "assets/images/yenti_yenti_album_cover_1773324739021.png",
  ),
  RockTrack(
    title: "Peelings",
    artist: "Pushpa 2 The Rule",
    audioSource: "assets/audio/peelings_malayalam_lyrical_video_pushpa_2_the_rule_allu_arjun_rashmika_sukumar_dsp.mp3",
    image: "assets/images/chikni_chameli_album_cover_1773324776197.png",
  ),
];

class RockScreen extends StatefulWidget {
  const RockScreen({super.key});

  @override
  State<RockScreen> createState() => _RockScreenState();
}

class _RockScreenState extends State<RockScreen> {
  late AudioPlayer _audioPlayer;
  int _currentIndex = 0;
  bool _showMiniPlayer = false;
  final Color rockCrimson = Colors.redAccent;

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
      final source = rockPlaylist[index].audioSource;
      if (source.startsWith('http')) {
        await _audioPlayer.setUrl(source);
      } else {
        await _audioPlayer.setAsset(source);
      }
      _audioPlayer.play();
    } catch (e) {
      debugPrint("Rock Playback Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Darken background to pitch black
      body: Stack(
        children: [
          const _RockAnimatedBackground(),
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildHeader("ROCK", rockCrimson),
              _buildRockIntro(),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _trackItemLoader(index),
                  childCount: rockPlaylist.length,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),

          // --- CRIMSON MINI PLAYER ---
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
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(
            opacity: value.clamp(0.0, 1.0),
            child: _buildRockTrackTile(index),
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
            Image.asset(rockPlaylist[0].image, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(color: Colors.grey.withValues(alpha: 0.2))),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, const Color(0xFF0A0303).withValues(alpha: 0.8), const Color(0xFF0A0303)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRockIntro() {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("RAW POWER", style: TextStyle(color: Colors.indigoAccent, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 2)),
            SizedBox(height: 10),
            Text("Distorted guitars, heavy drums, and pure energy. Turn it up to eleven.", 
              style: TextStyle(color: Colors.white70, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildRockTrackTile(int index) {
    bool isPlaying = _showMiniPlayer && _currentIndex == index;
    final track = rockPlaylist[index];
    final color = isPlaying ? Colors.orangeAccent : rockCrimson;
    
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
    final song = rockPlaylist[_currentIndex];
    final color = rockCrimson;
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
                BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 40, spreadRadius: -5),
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
                    border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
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
                                Text("LIVE STAGE ACTIVE", maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                              ],
                            ),
                          ),
                          _RockPlayPauseBtn(player: _audioPlayer),
                          IconButton(icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 28),
                            onPressed: () => _currentIndex < rockPlaylist.length - 1 ? _initAndPlay(_currentIndex + 1) : null),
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
        playlist: rockPlaylist,
        initialIndex: _currentIndex,
        positionDataStream: _positionDataStream,
        accentColor: rockCrimson,
      ),
      transitionsBuilder: (context, anim, secAnim, child) => SlideTransition(
        position: anim.drive(Tween(begin: const Offset(0, 1), end: Offset.zero).chain(CurveTween(curve: Curves.easeOutQuart))),
        child: child,
      ),
    ));
  }
}

// ==========================================
// FULL PLAYER SCREEN (ROCK INDIGO THEME)
// ==========================================

class NowPlayingScreen extends StatelessWidget {
  final AudioPlayer audioPlayer;
  final List<RockTrack> playlist;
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
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.network(song.image, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(color: Colors.grey.withValues(alpha: 0.2))),
            BackdropFilter(filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30), child: Container(color: Colors.black.withValues(alpha: 0.7))),
          ],
        );
      } else {
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(song.image, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(color: Colors.grey.withValues(alpha: 0.2))),
            BackdropFilter(filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30), child: Container(color: Colors.black.withValues(alpha: 0.7))),
          ],
        );
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0A0303),
      body: Stack(
        children: [
          buildBgImage(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [IconButton(icon: const Icon(Icons.expand_more, size: 40, color: Colors.white), onPressed: () => Navigator.pop(context)), const Text("AMPLIFIED ROCK SESSION", style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 2)), const Icon(Icons.more_vert, color: Colors.white)]),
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
                    _RockPlayPauseBtn(player: audioPlayer),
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

class _RockPlayPauseBtn extends StatelessWidget {
  final AudioPlayer player;
  const _RockPlayPauseBtn({required this.player});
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
class _RockAnimatedBackground extends StatefulWidget {
  const _RockAnimatedBackground();
  @override
  State<_RockAnimatedBackground> createState() => _RockAnimatedBackgroundState();
}

class _RockAnimatedBackgroundState extends State<_RockAnimatedBackground> with TickerProviderStateMixin {
  late AnimationController _glowController;
  late AnimationController _particleController;
  final List<_EmberParticle> _particles = List.generate(45, (index) => _EmberParticle());

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
    _particleController = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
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
        Positioned.fill(child: Container(color: const Color(0xFF0A0303))),
        AnimatedBuilder(
          animation: _glowController,
          builder: (context, child) {
            return Stack(
              children: [
                _buildOrb(bottom: -50 + (20 * _glowController.value), left: -100, color: Colors.redAccent.withValues(alpha: 0.15), size: 600),
                _buildOrb(top: -100 - (15 * _glowController.value), right: -50, color: Colors.orangeAccent.withValues(alpha: 0.1), size: 500),
                _buildOrb(top: 300, left: MediaQuery.of(context).size.width / 2 - 250, color: Colors.deepOrange.withValues(alpha: 0.05), size: 500),
              ],
            );
          },
        ),
        AnimatedBuilder(
          animation: _particleController,
          builder: (context, child) {
            return Stack(
              children: _particles.map((p) {
                final progress = (_particleController.value + p.offset) % 1.0;
                return Positioned(
                  left: p.x * MediaQuery.of(context).size.width + (math.sin(progress * math.pi * 4) * 20),
                  bottom: (progress * MediaQuery.of(context).size.height * 1.2) - 50,
                  child: Opacity(
                    opacity: (math.sin(progress * math.pi) * p.maxOpacity).clamp(0.0, 1.0),
                    child: Container(
                      width: p.size,
                      height: p.size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: p.color, blurRadius: p.size * 2)],
                        color: p.color,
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

class _EmberParticle {
  final double x = math.Random().nextDouble();
  final double size = math.Random().nextDouble() * 4 + 1;
  final double offset = math.Random().nextDouble();
  final double maxOpacity = math.Random().nextDouble() * 0.6 + 0.2;
  final Color color = math.Random().nextBool() ? Colors.redAccent : Colors.orangeAccent;
}
