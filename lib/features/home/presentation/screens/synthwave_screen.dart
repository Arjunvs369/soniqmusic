import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';
import 'package:soniq/features/home/presentation/screens/liked_songs_screen.dart';

// --- DATA MODEL ---
class SynthTrack {
  final String title;
  final String artist;
  final String audioSource;
  final String image;
  SynthTrack({required this.title, required this.artist, required this.audioSource, required this.image});
}

// --- MOCK DATA (80s Retro Theme) ---
final List<SynthTrack> synthPlaylist = [
  SynthTrack(
    title: "Athinthom",
    artist: "S.P. Balasubrahmanyam",
    audioSource: "assets/audio/athinthom_video_song_chandramukhi_movie_songs_4k_full_hd_rajinikanth_sp_balasubrahmanyam.mp3",
    image: "assets/images/organic_flow_album_cover_1773315933935.png",
  ),
  SynthTrack(
    title: "Veera Raja Veera",
    artist: "A.R. Rahman",
    audioSource: "assets/audio/veera_raja_veera_full_video_ps2_tamil_arrahman_mani_ratnam_jayam_ravi_sobhita_dhulipala.mp3",
    image: "assets/images/manasilaayo_album_cover_1773324700759.png",
  ),
  SynthTrack(
    title: "Thalaa",
    artist: "Deepak Dev",
    audioSource: "assets/audio/thalaa_video_song_chotta_mumbai_mohanlal_bhavana_siddique_jagathy_indrajith.mp3",
    image: "assets/images/ay_hairathe_album_cover_1773316159886.png",
  ),
  SynthTrack(
    title: "Thakilu Pukilu",
    artist: "M.G. Sreekumar, Sujatha",
    audioSource: "assets/audio/thakilu_pukilu_video_song_4k_remastered_ravanaprabhu_mohanlal_mg_sreekumar_sujatha_mohan.mp3",
    image: "assets/images/chatha_pacha_album_cover_1773324837959.png",
  ),
  SynthTrack(
    title: "Kadukittu Varuthoru",
    artist: "Alex Paul",
    audioSource: "assets/audio/kadukittu_varuthoru_audio_song_hallo_cochin_ibrahim_sangeetha_prabhu_alex_paul.mp3",
    image: "assets/images/chikni_chameli_album_cover_1773324776197.png",
  ),
  SynthTrack(
    title: "Bha Bha Ba",
    artist: "Shaan Rahman",
    audioSource: "assets/audio/bha_bha_ba_azhinjattam_video_song_mohanlal_dilieep_shaan_rahman_mg_sreekumar_vineeth.mp3",
    image: "assets/images/malare_album_cover_1773314856220.png",
  ),
  SynthTrack(
    title: "Ullasa Gaayike",
    artist: "Shaan Rahman",
    audioSource: "assets/audio/ullasa_gaayike_adi_kapyare_koottamani_video_shaan_rahman_manu_manjith_dhyan_sreenivasan.mp3",
    image: "assets/images/lajjavathiye_album_cover_1773314873796.png",
  ),
  SynthTrack(
    title: "Pathinalam Ravinte",
    artist: "William Francis",
    audioSource: "assets/audio/pathinalam_ravinte_video_song_jayaram_kalidas_g_prajith_william_francis_gokulam_gopalan.mp3",
    image: "assets/images/minnalvala_album_cover_1773315596593.png",
  ),
  SynthTrack(
    title: "Oru Kathilola Njan",
    artist: "M.G. Sreekumar, Sujatha",
    audioSource: "assets/audio/oru_kathilola_njan_video_song_vettam_dileep_bhavna_pani_m_g_sreekumar_sujatha.mp3",
    image: "assets/images/buttabomma_album_cover_1773324684769.png",
  ),
  SynthTrack(
    title: "Kudukku",
    artist: "Vineeth Sreenivasan",
    audioSource: "assets/audio/kudukku_lyric_video_love_action_drama_song_nivin_pauly_nayanthara_vineeth_sreenivasan_shaan_rahman.mp3",
    image: "assets/images/monica_album_cover_1773324721285.png",
  ),
];

class SynthwaveScreen extends StatefulWidget {
  const SynthwaveScreen({super.key});

  @override
  State<SynthwaveScreen> createState() => _SynthwaveScreenState();
}

class _SynthwaveScreenState extends State<SynthwaveScreen> {
  late AudioPlayer _audioPlayer;
  int _currentIndex = 0;
  bool _showMiniPlayer = false;
  final Color synthCyan = const Color(0xFF00E5FF);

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
          (position, bufferedPosition, duration) => PositionData(
              position, bufferedPosition, duration ?? Duration.zero));

  Future<void> _initAndPlay(int index) async {
    setState(() {
      _currentIndex = index;
      _showMiniPlayer = true;
    });
    try {
      final source = synthPlaylist[index].audioSource;
      if (source.startsWith('http')) {
        await _audioPlayer.setUrl(source);
      } else {
        await _audioPlayer.setAsset(source);
      }
      _audioPlayer.play();
    } catch (e) {
      debugPrint("Synthwave Playback Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const _SynthAnimatedBackground(),
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildSliverHeader(),
              _buildIntroSection(),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _trackItemLoader(index),
                  childCount: synthPlaylist.length,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),

          // --- FLOATING CYAN MINI PLAYER ---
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

  Widget _buildSliverHeader() {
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
        title: Text("SYNTHWAVE", style: TextStyle(color: synthCyan, fontWeight: FontWeight.w900, letterSpacing: 5, fontSize: 18, 
          shadows: [Shadow(color: synthCyan.withValues(alpha: 0.8), blurRadius: 15)])),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(synthPlaylist[0].image, fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.8), Colors.black],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntroSection() {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("RETRO-FUTURISM", style: TextStyle(color: Color(0xFF00E5FF), fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.5)),
            SizedBox(height: 10),
            Text("Analog warmth meets digital precision. Curated for the nocturnal grid runner.", 
              style: TextStyle(color: Colors.white70, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackTile(int index) {
    bool isPlaying = _showMiniPlayer && _currentIndex == index;
    final track = synthPlaylist[index];
    final color = isPlaying ? const Color(0xFFFF007F) : synthCyan;
    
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
    final song = synthPlaylist[_currentIndex];
    final color = const Color(0xFF00E5FF);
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
                                Text("NEON GRID ACTIVE", maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                              ],
                            ),
                          ),
                          _MiniPlayBtn(player: _audioPlayer),
                          IconButton(icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 28),
                            onPressed: () => _currentIndex < synthPlaylist.length - 1 ? _initAndPlay(_currentIndex + 1) : null),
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
        playlist: synthPlaylist,
        initialIndex: _currentIndex,
        positionDataStream: _positionDataStream,
        accentColor: synthCyan,
      ),
      transitionsBuilder: (context, anim, secAnim, child) => SlideTransition(
        position: anim.drive(Tween(begin: const Offset(0, 1), end: Offset.zero).chain(CurveTween(curve: Curves.easeOutQuart))),
        child: child,
      ),
    ));
  }
}

// ==========================================
// FULL PLAYER (RETRO CYAN THEME)
// ==========================================

class NowPlayingScreen extends StatelessWidget {
  final AudioPlayer audioPlayer;
  final List<SynthTrack> playlist;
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
      body: Stack(
        children: [
          buildBgImage(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [IconButton(icon: const Icon(Icons.expand_more, size: 40, color: Colors.white), onPressed: () => Navigator.pop(context)), const Text("NEON LINK ESTABLISHED", style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 2)), const Icon(Icons.more_vert, color: Colors.white)]),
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
                    _BigPlayPauseBtn(player: audioPlayer),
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

// --- SHARED CLASSES ---

class _MiniPlayBtn extends StatelessWidget {
  final AudioPlayer player;
  const _MiniPlayBtn({required this.player});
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

class _BigPlayPauseBtn extends StatelessWidget {
  final AudioPlayer player;
  const _BigPlayPauseBtn({required this.player});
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
class _SynthAnimatedBackground extends StatefulWidget {
  const _SynthAnimatedBackground();
  @override
  State<_SynthAnimatedBackground> createState() => _SynthAnimatedBackgroundState();
}

class _SynthAnimatedBackgroundState extends State<_SynthAnimatedBackground> with TickerProviderStateMixin {
  late AnimationController _glowController;
  late AnimationController _gridController;
  final List<_NeonParticle> _particles = List.generate(15, (index) => _NeonParticle());

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
    _gridController = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();
  }

  @override
  void dispose() {
    _glowController.dispose();
    _gridController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: Container(color: const Color(0xFF0F0F1A))),
        AnimatedBuilder(
          animation: _glowController,
          builder: (context, child) {
            return Stack(
              children: [
                _buildOrb(top: -150 + (20 * _glowController.value), right: -100, color: const Color(0xFFFF007F).withValues(alpha: 0.15), size: 600),
                _buildOrb(bottom: -150 - (20 * _glowController.value), left: -150, color: const Color(0xFF00E5FF).withValues(alpha: 0.12), size: 700),
              ],
            );
          },
        ),
        AnimatedBuilder(
          animation: _gridController,
          builder: (context, child) {
            return Stack(
              children: _particles.map((p) {
                return Positioned(
                  left: p.x * MediaQuery.of(context).size.width,
                  top: (p.y * MediaQuery.of(context).size.height + (_gridController.value * p.speed * 400)) % MediaQuery.of(context).size.height,
                  child: Opacity(
                    opacity: p.opacity,
                    child: Container(
                      width: p.size,
                      height: p.size * 5,
                      decoration: BoxDecoration(
                        color: p.isCyan ? const Color(0xFF00E5FF) : const Color(0xFFFF007F),
                        borderRadius: BorderRadius.circular(p.size),
                        boxShadow: [BoxShadow(color: p.isCyan ? const Color(0xFF00E5FF) : const Color(0xFFFF007F), blurRadius: 10)],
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

class _NeonParticle {
  final double x = math.Random().nextDouble();
  final double y = math.Random().nextDouble();
  final double size = math.Random().nextDouble() * 2 + 1;
  final double speed = math.Random().nextDouble() * 0.8 + 0.4;
  final double opacity = math.Random().nextDouble() * 0.6 + 0.2;
  final bool isCyan = math.Random().nextBool();
}
