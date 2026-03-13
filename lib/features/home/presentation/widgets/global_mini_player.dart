import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:soniq/features/home/presentation/screens/liked_songs_screen.dart';
import '../../../../core/theme/app_colors.dart';

class GlobalMiniPlayer extends StatelessWidget {
  final AudioPlayer audioPlayer;
  final VoidCallback onTap;

  const GlobalMiniPlayer({
    super.key,
    required this.audioPlayer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        height: 65,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E22), // Premium dark grey
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, -2),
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
                    // 1. Song Art (Mock)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.network(
                        "https://picsum.photos/seed/music/100",
                        width: 45,
                        height: 45,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // 2. Song Info
                    const Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Timeless Bond",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            "Gokul Gopakumar",
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // 3. Heart (Like) Button
                    ValueListenableBuilder<List<Map<String, String>>>(
                      valueListenable: LikedSongsManager.likedTracksNotifier,
                      builder: (context, likedTracks, child) {
                        final isLiked = LikedSongsManager.isLiked("Timeless Bond"); // Hardcoded as per current impl
                        return IconButton(
                          icon: Icon(
                            isLiked ? Icons.favorite : Icons.favorite_border, 
                            color: isLiked ? AppColors.primaryPurple : Colors.white70, 
                            size: 20
                          ),
                          onPressed: () {
                            LikedSongsManager.addTrack(
                              context,
                              title: "Timeless Bond",
                              artist: "Gokul Gopakumar",
                              image: "https://picsum.photos/seed/music/100",
                              audioSource: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3",
                              isLocal: false,
                            );
                          },
                        );
                      },
                    ),
                    // 4. Play/Pause Button
                    StreamBuilder<bool>(
                      stream: audioPlayer.playingStream,
                      builder: (context, snapshot) {
                        final isPlaying = snapshot.data ?? false;
                        return IconButton(
                          icon: Icon(
                            isPlaying ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                          ),
                          onPressed: () => isPlaying
                              ? audioPlayer.pause()
                              : audioPlayer.play(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            // 4. THE RUNNING LINE (Progress Indicator)
            StreamBuilder<Duration>(
              stream: audioPlayer.positionStream,
              builder: (context, snapshot) {
                final position = snapshot.data ?? Duration.zero;
                final total =
                    audioPlayer.duration ?? const Duration(minutes: 1);
                return LinearProgressIndicator(
                  value: total.inMilliseconds > 0
                      ? position.inMilliseconds / total.inMilliseconds
                      : 0.0,
                  backgroundColor: Colors.white10,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primaryPurple,
                  ),
                  minHeight: 2,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
