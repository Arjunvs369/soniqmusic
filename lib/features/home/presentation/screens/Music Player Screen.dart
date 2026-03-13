import 'package:flutter/material.dart';
import 'package:soniq/core/theme/app_colors.dart';
  
class MusicPlayerScreen extends StatelessWidget {
  final String title;
  final String artist;
  const MusicPlayerScreen({super.key, required this.title, required this.artist});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const SizedBox(height: 100),
          Center(child: Container(height: 300, width: 300, decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white10)))),
          const SizedBox(height: 40),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          Text(artist, style: const TextStyle(color: Colors.white54, fontSize: 16)),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(40.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
                Icon(Icons.shuffle, color: Colors.white54),
                Icon(Icons.skip_previous, color: Colors.white, size: 40),
                Icon(Icons.play_circle_fill, color: AppColors.primaryPurple, size: 80),
                Icon(Icons.skip_next, color: Colors.white, size: 40),
                Icon(Icons.repeat, color: Colors.white54),
              ],
            ),
          ),
          const SizedBox(height: 50),
        ],
      ),
    );
  }
}