import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class NowPlayingScreen extends StatelessWidget {
  const NowPlayingScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2D1B4E), AppColors.background],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                _buildHeader(),
                const Spacer(),
                Text("NEON DRIFT", style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.white)),
                Text("HYPER-DRIVE UNIT", style: TextStyle(fontSize: 18, color: AppColors.primaryPurple, letterSpacing: 1.5)),
                const Spacer(),
                _buildPlaybackControls(),
                const SizedBox(height: 30),
                _buildVotingPanel(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVotingPanel() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.white24),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {},
              icon: Icon(Icons.thumb_down, color: Colors.white70),
              label: Text("SKIP (2)", style: TextStyle(color: Colors.white)),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {},
              icon: Icon(Icons.playlist_add, color: AppColors.primaryPurple),
              label: Text("NEXT", style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Icon(Icons.shuffle, color: Colors.white54),
        Icon(Icons.skip_previous, color: Colors.white, size: 40),
        Container(
          height: 70, width: 70,
          decoration: BoxDecoration(color: AppColors.primaryPurple, shape: BoxShape.circle),
          child: Icon(Icons.pause, color: Colors.white, size: 35),
        ),
        Icon(Icons.skip_next, color: Colors.white, size: 40),
        Icon(Icons.repeat, color: Colors.white54),
      ],
    );
  }

  Widget _buildHeader() {
     return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Icon(Icons.keyboard_arrow_down, color: Colors.white),
        Column(
          children: [
            Text("NOW PLAYING FROM", style: TextStyle(color: Colors.white54, fontSize: 10)),
            Text("Cyber-Punk Essentials", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        Icon(Icons.more_vert, color: Colors.white),
      ],
    );
  }
}