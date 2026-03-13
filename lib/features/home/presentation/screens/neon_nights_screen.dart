import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:share_plus/share_plus.dart';
import 'package:rxdart/rxdart.dart';
import 'package:soniq/features/home/presentation/screens/liked_songs_screen.dart';

// --- DATA MODEL ---
class SongModel {
  final String title;
  final String artist;
  final String audioSource;
  final String image;
  SongModel({
    required this.title,
    required this.artist,
    required this.audioSource,
    required this.image,
  });
}

// --- MOCK DATA ---
final List<SongModel> neonPlaylist = [
  SongModel(
    title: "Illuminati",
    artist: "Sushin Shyam, Dabzee",
    audioSource: "assets/audio/illuminati_music_video_sushin_shyam_dabzee_vinayak_sasikumar_think_originals.mp3",
    image: "assets/images/organic_flow_album_cover_1773315933935.png", // Using organic flow as a high-quality neon fit
  ),
  SongModel(
    title: "Oorum Blood",
    artist: "Sai Abhyankkar, Paal Dabba",
    audioSource: "assets/audio/oorum_blood_dude_pradeep_ranganathan_mamitha_sai_abhyankkar_keerthiswaran_paal_dabba_mythri.mp3",
    image: "assets/images/oorum_blood_album_cover_1773315267151.png",
  ),
  SongModel(
    title: "Minnalvala",
    artist: "Jakes Bejoy, Sid Sriram, Sithara",
    audioSource: "assets/audio/narivetta_minnalvala_video_song_tovino_thomas_anuraj_manohar_jakes_bejoy_sid_sriram_sithara.mp3",
    image: "assets/images/minnalvala_album_cover_1773315596593.png",
  ),
  SongModel(
    title: "Panjara Punch",
    artist: "Naslen, Vishnu Vijay",
    audioSource: "assets/audio/panjara_punch_alappuzha_gymkhana_khalid_rahman_naslen_anagha_vishnu_vijay_suhail_koya.mp3",
    image: "assets/images/chikni_chameli_album_cover_1773324776197.png",
  ),
  SongModel(
    title: "Kudukku",
    artist: "Vineeth Sreenivasan",
    audioSource: "assets/audio/kudukku_lyric_video_love_action_drama_song_nivin_pauly_nayanthara_vineeth_sreenivasan_shaan_rahman.mp3",
    image: "assets/images/chatha_pacha_album_cover_1773324837959.png", // Using chatha pacha premium cover for energy
  ),
  SongModel(
    title: "Thalla Vibe",
    artist: "Ganapathi, Bibin Ashok",
    audioSource: "assets/audio/thalla_vibe_prakambanam_ganapathi_sagar_sheethal_vijesh_panathur_bibin_ashok_vinayak.mp3",
    image: "assets/images/ilakozhiye_album_cover_1773315918672.png",
  ),
  SongModel(
    title: "Delulu",
    artist: "Fejo, Bibin Ashok",
    audioSource: "assets/audio/delulu_delulu_video_athi_bheekara_kaamukan_fejo_bibin_ashok_lukman_drishya_ye3ymg8dcym.mp3",
    image: "assets/images/yenti_yenti_album_cover_1773324739021.png",
  ),
  SongModel(
    title: "Rowdy Baby",
    artist: "Dhanush, Sai Pallavi",
    audioSource: "assets/audio/maari_2_rowdy_baby_video_song_dhanush_sai_pallavi_yuvan_shankar_raja_balaji_mohan.mp3",
    image: "assets/images/rowdy_baby_album_cover_1773324667359.png",
  ),
  SongModel(
    title: "Buttabomma",
    artist: "Armaan Malik",
    audioSource: "assets/audio/buttabomma_8d_audio_ala_vaikunthapurramuloo_telugu_use_headphones_spy_music.mp3",
    image: "assets/images/buttabomma_album_cover_1773324684769.png",
  ),
];

class NeonNightsScreen extends StatefulWidget {
  const NeonNightsScreen({super.key});
  @override
  State<NeonNightsScreen> createState() => _NeonNightsScreenState();
}

class _NeonNightsScreenState extends State<NeonNightsScreen>
    with TickerProviderStateMixin {
  late AudioPlayer _audioPlayer;
  int _currentIndex = 0;
  bool _showMiniPlayer = false;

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

  Future<void> _initAndPlay(int index) async {
    setState(() {
      _currentIndex = index;
      _showMiniPlayer = true;
    });
    try {
      final source = neonPlaylist[index].audioSource;
      if (source.startsWith('http')) {
        await _audioPlayer.setUrl(source);
      } else {
        await _audioPlayer.setAsset(source);
      }
      _audioPlayer.play();
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  // Combine position and duration into one stream for the running line
  Stream<PositionData> get _positionDataStream =>
      Rx.combineLatest3<Duration, Duration, Duration?, PositionData>(
        _audioPlayer.positionStream,
        _audioPlayer.bufferedPositionStream,
        _audioPlayer.durationStream,
        (position, bufferedPosition, duration) =>
            PositionData(position, bufferedPosition, duration ?? Duration.zero),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              _buildSliverHeader(),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 25, 20, 10),
                  child: Row(
                    children: [
                      _playlistActionBtn(Icons.play_arrow_rounded, true),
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
                    childCount: neonPlaylist.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 150)),
            ],
          ),

          // --- INTERACTIVE MINI PLAYER ---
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

  Widget _buildMiniPlayer() {
    final currentSong = neonPlaylist[_currentIndex];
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
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 40,
                spreadRadius: 5,
              ),
            ],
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
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              currentSong.artist,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.4),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _PlayPauseButton(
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
                        onPressed: _playNext,
                      ),
                    ],
                  ),
                ),
              ),
              StreamBuilder<PositionData>(
                stream: _positionDataStream,
                builder: (context, snapshot) {
                  final positionData = snapshot.data;
                  final position = positionData?.position ?? Duration.zero;
                  final total = positionData?.duration ?? Duration.zero;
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
              playlist: neonPlaylist,
              initialIndex: _currentIndex,
              positionDataStream:
                  _positionDataStream, // Pass the combined stream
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

  void _playNext() {
    if (_currentIndex < neonPlaylist.length - 1)
      _initAndPlay(_currentIndex + 1);
  }

  // Build helpers omitted for brevity (same as previous)
  Widget _buildSliverHeader() => SliverAppBar(
    expandedHeight: 320,
    pinned: true,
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
        "NEON NIGHTS",
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 16,
          letterSpacing: 2,
        ),
      ),
      background: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(neonPlaylist[0].image, fit: BoxFit.cover),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black.withOpacity(0.2), Colors.black],
              ),
            ),
          ),
        ],
      ),
    ),
  );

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

  Widget _buildTrackTile(int index) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.04),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withOpacity(0.05)),
    ),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      onTap: () => _initAndPlay(index),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.asset(
          neonPlaylist[index].image,
          width: 45,
          height: 45,
          fit: BoxFit.cover,
        ),
      ),
      title: Text(
        neonPlaylist[index].title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        neonPlaylist[index].artist.toUpperCase(),
        style: TextStyle(
          color: Colors.white.withOpacity(0.3),
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
      trailing: ValueListenableBuilder<List<Map<String, String>>>(
        valueListenable: LikedSongsManager.likedTracksNotifier,
        builder: (context, likedTracks, child) {
          final track = neonPlaylist[index];
          final isLiked = LikedSongsManager.isLiked(track.title);
          return GestureDetector(
            onTap: () {
              LikedSongsManager.addTrack(
                context,
                title: track.title,
                artist: track.artist,
                image: track.image,
                audioSource: track.audioSource,
              );
            },
            child: Icon(
              isLiked ? Icons.favorite : Icons.favorite_border,
              color: isLiked ? const Color(0xFFC5A059) : Colors.white24,
            ),
          );
        },
      ),
    ),
  );
}

// ==========================================
// THE FULL PLAYER (SEEKING ENABLED)
// ==========================================
class NowPlayingScreen extends StatelessWidget {
  final AudioPlayer audioPlayer;
  final List<SongModel> playlist;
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
    final currentSong = playlist[initialIndex];
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(currentSong.image),
                fit: BoxFit.cover,
                scale: 1.2,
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
                        currentSong.image,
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
                              currentSong.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              currentSong.artist.toUpperCase(),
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
                          final isLiked = LikedSongsManager.isLiked(
                            currentSong.title,
                          );
                          return GestureDetector(
                            onTap: () {
                              LikedSongsManager.addTrack(
                                context,
                                title: currentSong.title,
                                artist: currentSong.artist,
                                image: currentSong.image,
                                audioSource: currentSong.audioSource,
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

                  // --- INTERACTIVE SEEK BAR (RUNNING LINE) ---
                  StreamBuilder<PositionData>(
                    stream: positionDataStream,
                    builder: (context, snapshot) {
                      final positionData = snapshot.data;
                      final position = positionData?.position ?? Duration.zero;
                      final total = positionData?.duration ?? Duration.zero;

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
                      _PlayPauseButton(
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

// --- REUSABLE PLAY/PAUSE BUTTON ---
class _PlayPauseButton extends StatelessWidget {
  final AudioPlayer player;
  final double size;
  final Color? color;
  const _PlayPauseButton({required this.player, this.size = 45, this.color});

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

// Data holder for combined stream
class PositionData {
  final Duration position;
  final Duration bufferedPosition;
  final Duration duration;
  PositionData(this.position, this.bufferedPosition, this.duration);
}
