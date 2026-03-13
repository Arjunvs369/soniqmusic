import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:share_plus/share_plus.dart';
import 'package:soniq/features/home/domain/entities/song_model.dart';
import 'package:soniq/features/home/presentation/screens/liked_songs_screen.dart';

class NowPlayingScreen extends StatefulWidget {
  final AudioPlayer audioPlayer;
  final List<SongModel> playlist;
  final int initialIndex;

  const NowPlayingScreen({super.key, required this.audioPlayer, required this.playlist, required this.initialIndex});

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    return "${duration.inMinutes}:${twoDigits(duration.inSeconds.remainder(60))}";
  }

  @override
  Widget build(BuildContext context) {
    final currentSong = widget.playlist[_currentIndex];

    return Scaffold(
      body: Stack(
        children: [
          // 1. Background Blur
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(image: AssetImage(currentSong.imageUrl), fit: BoxFit.cover),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(color: Colors.black.withOpacity(0.5)),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                children: [
                  _buildHeader(),
                  const Spacer(),
                  const Text("നേരോർമ്മകൾ, തേനോർമ്മകൾ", textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 40),
                  
                  // 2. Song Detail Card
                  _buildSongDetailCard(currentSong),
                  const SizedBox(height: 30),

                  // 3. Spotify Slider Logic
                  StreamBuilder<Duration>(
                    stream: widget.audioPlayer.positionStream,
                    builder: (context, snapshot) {
                      final position = snapshot.data ?? Duration.zero;
                      final total = widget.audioPlayer.duration ?? Duration.zero;
                      return Column(
                        children: [
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(trackHeight: 2, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6), activeTrackColor: Colors.white, inactiveTrackColor: Colors.white24, thumbColor: Colors.white),
                            child: Slider(
                              value: position.inSeconds.toDouble(),
                              max: total.inSeconds.toDouble() > 0 ? total.inSeconds.toDouble() : 1.0,
                              onChanged: (val) => widget.audioPlayer.seek(Duration(seconds: val.toInt())),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_formatDuration(position), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                              Text(_formatDuration(total), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                            ],
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // 4. PRECISE PLAYER CONTROLS
                  _buildPlayerControls(),
                  
                  const SizedBox(height: 20),
                  _buildFooterActions(currentSong),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(icon: const Icon(Icons.expand_more, size: 35, color: Colors.white), onPressed: () => Navigator.pop(context)),
        const Text("RECOMMENDED FOR YOU", style: TextStyle(color: Colors.white, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
        IconButton(icon: const Icon(Icons.more_vert, color: Colors.white), onPressed: () {}),
      ],
    );
  }

  Widget _buildSongDetailCard(SongModel song) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.black.withOpacity(0.4), borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset(song.imageUrl, width: 50, height: 50, fit: BoxFit.cover)),
          const SizedBox(width: 15),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(song.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            Text(song.artist, style: const TextStyle(color: Colors.white60, fontSize: 12)),
          ])),
          const Icon(Icons.close, color: Colors.white70),
          const SizedBox(width: 15),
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
                    image: song.imageUrl,
                    audioSource: song.audioUrl,
                  );
                },
                child: Icon(
                  isLiked ? Icons.favorite : Icons.favorite_border,
                  color: isLiked ? Colors.pinkAccent : Colors.white,
                  size: 28,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        const Icon(Icons.shuffle, color: Color(0xFF1DB954), size: 28),
        IconButton(icon: const Icon(Icons.skip_previous, color: Colors.white, size: 45), onPressed: () {}),
        StreamBuilder<bool>(
          stream: widget.audioPlayer.playingStream,
          builder: (context, snapshot) {
            final playing = snapshot.data ?? false;
            return GestureDetector(
              onTap: () => playing ? widget.audioPlayer.pause() : widget.audioPlayer.play(),
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Icon(playing ? Icons.pause : Icons.play_arrow, color: Colors.black, size: 40),
              ),
            );
          },
        ),
        IconButton(icon: const Icon(Icons.skip_next, color: Colors.white, size: 45), onPressed: () {}),
        const Icon(Icons.timer_outlined, color: Colors.white, size: 28),
      ],
    );
  }

  Widget _buildFooterActions(SongModel song) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Icon(Icons.speaker_group_outlined, color: Colors.white70),
        const Spacer(),
        IconButton(icon: const Icon(Icons.share_outlined, color: Colors.white70), onPressed: () => Share.share("Check this out: ${song.title}")),
        const SizedBox(width: 20),
        const Icon(Icons.queue_music, color: Colors.white70),
      ],
    );
  }
}