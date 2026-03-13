import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';
import 'package:soniq/features/home/presentation/screens/liked_songs_screen.dart';

// --- DATA MODEL ---
class PopTrack {
  final String title;
  final String artist;
  final String audioSource;
  final String image;
  PopTrack({required this.title, required this.artist, required this.audioSource, required this.image});
}

final List<PopTrack> popPlaylist = [
  PopTrack(
    title: "Rowdy Baby",
    artist: "Dhanush, Sai Pallavi",
    audioSource: "assets/audio/maari_2_rowdy_baby_video_song_dhanush_sai_pallavi_yuvan_shankar_raja_balaji_mohan.mp3",
    image: "assets/images/rowdy_baby_album_cover_1773324667359.png",
  ),
  PopTrack(
    title: "Buttabomma",
    artist: "Armaan Malik",
    audioSource: "assets/audio/buttabomma_8d_audio_ala_vaikunthapurramuloo_telugu_use_headphones_spy_music.mp3",
    image: "assets/images/buttabomma_album_cover_1773324684769.png",
  ),
  PopTrack(
    title: "Manasilaayo",
    artist: "Anirudh Ravichander",
    audioSource: "assets/audio/manasilaayo_video_vettaiyan_rajinikanth_anirudh_ravichander_manju_warrier_t_j_gnanavel.mp3",
    image: "assets/images/manasilaayo_album_cover_1773324700759.png",
  ),
  PopTrack(
    title: "Monica",
    artist: "Anirudh Ravichander",
    audioSource: "assets/audio/monica_lyric_video_coolie_superstar_rajinikanth_sun_pictures_lokesh_anirudh_pooja_hegde.mp3",
    image: "assets/images/monica_album_cover_1773324721285.png",
  ),
  PopTrack(
    title: "Yenti Yenti",
    artist: "Chinmayi Sripaada",
    audioSource: "assets/audio/yenti_yenti_full_video_song_vijay_deverakonda_rashmika_mandanna_gopi_sunder_geetha_govindam.mp3",
    image: "assets/images/yenti_yenti_album_cover_1773324739021.png",
  ),
  PopTrack(
    title: "Chammak Challo",
    artist: "Akon",
    audioSource: "assets/audio/chammak_challo_raone.mp3",
    image: "assets/images/chammak_challo_album_cover_1773324757156.png",
  ),
  PopTrack(
    title: "Chikni Chameli",
    artist: "Shreya Ghoshal",
    audioSource: "assets/audio/new_trending_song_song_trending_song_trending_song_trending_chikni_chameli_ful_song.mp3",
    image: "assets/images/chikni_chameli_album_cover_1773324776197.png",
  ),
  PopTrack(
    title: "Othaiyadi Pathayila",
    artist: "Anirudh Ravichander",
    audioSource: "assets/audio/othaiyadi_pathayila_8k4k_video_song_kanaa_dhibu_ninan_thomas_anirudh_aishwarya_rajesh.mp3",
    image: "assets/images/neon_waves_art_1773250016930.png",
  ),
  PopTrack(
    title: "Ullasa Gaayike",
    artist: "Shaan Rahman",
    audioSource: "assets/audio/ullasa_gaayike_adi_kapyare_koottamani_video_shaan_rahman_manu_manjith_dhyan_sreenivasan.mp3",
    image: "assets/images/ether_flow_art_1773250118952.png",
  ),
];

class PopScreen extends StatefulWidget {
  const PopScreen({super.key});

  @override
  State<PopScreen> createState() => _PopScreenState();
}

class _PopScreenState extends State<PopScreen> {
  late AudioPlayer _audioPlayer;
  int _currentIndex = 0;
  bool _showMiniPlayer = false;
  final Color popTeal = Colors.tealAccent;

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

  // --- PROGRESS STREAM LOGIC ---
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
      final source = popPlaylist[index].audioSource;
      if (source.startsWith('http')) {
        await _audioPlayer.setUrl(source);
      } else {
        await _audioPlayer.setAsset(source);
      }
      _audioPlayer.play();
    } catch (e) {
      debugPrint("Pop Playback Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const _PopAnimatedBackground(),
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildHeader("POP", popTeal),
              _buildPopIntro(),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _trackItemLoader(index),
                  childCount: popPlaylist.length,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),

          // --- TEAL MINI PLAYER ---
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
            child: _buildPopTrackTile(index),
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
            Image.asset(popPlaylist[0].image, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(color: Colors.grey.withValues(alpha: 0.2))),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, const Color(0xFF0A051A).withValues(alpha: 0.8), const Color(0xFF0A051A)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopIntro() {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("VIBRANT BEATS", style: TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.5)),
            SizedBox(height: 10),
            Text("Catchy melodies and high-energy vocals curated for your spotlight moment.", 
              style: TextStyle(color: Colors.white70, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildPopTrackTile(int index) {
    bool isPlaying = _showMiniPlayer && _currentIndex == index;
    final track = popPlaylist[index];
    final color = isPlaying ? Colors.pinkAccent : popTeal;
    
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
    final song = popPlaylist[_currentIndex];
    final color = Colors.pinkAccent;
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
                                Text("STARDUST ACTIVE", maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: popTeal, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                              ],
                            ),
                          ),
                          _PopPlayPauseBtn(player: _audioPlayer),
                          IconButton(icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 28),
                            onPressed: () => _currentIndex < popPlaylist.length - 1 ? _initAndPlay(_currentIndex + 1) : null),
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
        playlist: popPlaylist,
        initialIndex: _currentIndex,
        positionDataStream: _positionDataStream,
        accentColor: popTeal,
      ),
      transitionsBuilder: (context, anim, secAnim, child) => SlideTransition(
        position: anim.drive(Tween(begin: const Offset(0, 1), end: Offset.zero).chain(CurveTween(curve: Curves.easeOutQuart))),
        child: child,
      ),
    ));
  }
}

// ==========================================
// FULL PLAYER SCREEN (POP TEAL THEME)
// ==========================================

class NowPlayingScreen extends StatelessWidget {
  final AudioPlayer audioPlayer;
  final List<PopTrack> playlist;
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
      backgroundColor: const Color(0xFF0A051A),
      body: Stack(
        children: [
          buildBgImage(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [IconButton(icon: const Icon(Icons.expand_more, size: 40, color: Colors.white), onPressed: () => Navigator.pop(context)), const Text("POP SESSION ACTIVE", style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 2)), const Icon(Icons.more_vert, color: Colors.white)]),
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
                            isLiked ? Icons.favorite : Icons.favorite_rounded, 
                            color: accentColor, 
                            size: 28
                          ),
                        );
                      },
                    ),
                  ]),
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
                    _PopBigPlayPauseBtn(player: audioPlayer),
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

class _PopPlayPauseBtn extends StatelessWidget {
  final AudioPlayer player;
  const _PopPlayPauseBtn({required this.player});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: player.playingStream,
      builder: (context, snapshot) {
        final playing = snapshot.data ?? false;
        return IconButton(icon: Icon(playing ? Icons.pause : Icons.play_arrow, color: Colors.white), onPressed: () => playing ? player.pause() : player.play());
      },
    );
  }
}

class _PopBigPlayPauseBtn extends StatelessWidget {
  final AudioPlayer player;
  const _PopBigPlayPauseBtn({required this.player});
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
class _PopAnimatedBackground extends StatefulWidget {
  const _PopAnimatedBackground();
  @override
  State<_PopAnimatedBackground> createState() => _PopAnimatedBackgroundState();
}

class _PopAnimatedBackgroundState extends State<_PopAnimatedBackground> with TickerProviderStateMixin {
  late AnimationController _glowController;
  late AnimationController _sparkleController;
  final List<_SparkleParticle> _particles = List.generate(40, (index) => _SparkleParticle());

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
    _sparkleController = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();
  }

  @override
  void dispose() {
    _glowController.dispose();
    _sparkleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: Container(color: const Color(0xFF0A051A))),
        AnimatedBuilder(
          animation: _glowController,
          builder: (context, child) {
            return Stack(
              children: [
                _buildOrb(top: -50 + (30 * _glowController.value), right: -100, color: Colors.tealAccent.withValues(alpha: 0.15), size: 600),
                _buildOrb(bottom: -100 - (20 * _glowController.value), left: -50, color: Colors.purpleAccent.withValues(alpha: 0.15), size: 500),
                _buildOrb(top: 200, left: MediaQuery.of(context).size.width / 2 - 200, color: Colors.pinkAccent.withValues(alpha: 0.05), size: 400),
              ],
            );
          },
        ),
        AnimatedBuilder(
          animation: _sparkleController,
          builder: (context, child) {
            return Stack(
              children: _particles.map((p) {
                final progress = (_sparkleController.value + p.offset) % 1.0;
                return Positioned(
                  left: p.x * MediaQuery.of(context).size.width,
                  top: (p.y * MediaQuery.of(context).size.height) - (progress * 200 * p.speed),
                  child: Opacity(
                    opacity: (math.sin(progress * math.pi).abs() * p.maxOpacity).clamp(0.0, 1.0),
                    child: Transform.rotate(
                      angle: progress * math.pi * 4 * p.spinDir,
                      child: Icon(
                        Icons.star,
                        color: p.isTeal ? Colors.tealAccent : Colors.pinkAccent,
                        size: p.size,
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

class _SparkleParticle {
  final double x = math.Random().nextDouble();
  final double y = math.Random().nextDouble();
  final double size = math.Random().nextDouble() * 6 + 2;
  final double speed = math.Random().nextDouble() * 0.5 + 0.5;
  final double offset = math.Random().nextDouble();
  final double maxOpacity = math.Random().nextDouble() * 0.4 + 0.1;
  final double spinDir = math.Random().nextBool() ? 1 : -1;
  final bool isTeal = math.Random().nextBool();
}
