import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:soniq/core/theme/app_colors.dart';
import 'package:soniq/features/home/presentation/widgets/global_mini_player.dart';
// Import your screens
import 'discovery_screen.dart'; // Example

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _currentIndex = 0;
  bool isMusicPlaying = true; // Controlled by your audio/service layer
  late AudioPlayer _globalAudioPlayer;

  // List of screens to display for each tab
  final List<Widget> _screens = [
    const DiscoveryScreen(), // Placeholder for Explore
    const Center(
      child: Text("Library Screen", style: TextStyle(color: Colors.white)),
    ),
    const Center(
      child: Text("Profile Screen", style: TextStyle(color: Colors.white)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      // Use IndexedStack to keep the state of pages alive when switching
      body: IndexedStack(index: _currentIndex, children: _screens),

      // Floating Action Button (The Visualizer)
      floatingActionButton: _buildVisualizerFAB(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      // THE GLOBAL PLAYER AREA
      // This Column ensures the MiniPlayer sits above the Bottom Nav
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isMusicPlaying)
            GlobalMiniPlayer(
              audioPlayer: _globalAudioPlayer,
              onTap: () => _openFullPlayer(context),
            ),
          _buildBottomNav(),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _globalAudioPlayer = AudioPlayer();
    // Set a sample URL so the mini player has data to show during development
    _globalAudioPlayer.setUrl(
      "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3",
    );
  }

  @override
  void dispose() {
    _globalAudioPlayer.dispose();
    super.dispose();
  }

  void _openFullPlayer(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(title: const Text('Now Playing')),
          body: const Center(
            child: Text('Full Player', style: TextStyle(color: Colors.white)),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomAppBar(
      color: Colors.black,
      notchMargin: 10,
      height: 70,
      shape: const CircularNotchedRectangle(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navIcon(0, Icons.home_filled, "HOME"),
          _navIcon(1, Icons.search, "EXPLORE"),
          const SizedBox(width: 48), // Space for FAB
          _navIcon(2, Icons.library_music_outlined, "LIBRARY"),
          _navIcon(3, Icons.person_outline, "PROFILE"),
        ],
      ),
    );
  }

  Widget _navIcon(int index, IconData icon, String label) {
    bool isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? AppColors.primaryPurple : AppColors.textGrey,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? AppColors.primaryPurple : AppColors.textGrey,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisualizerFAB() {
    return Container(
      height: 64,
      width: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Colors.blue, AppColors.primaryPurple],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.4),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Icon(Icons.bar_chart_rounded, color: Colors.white, size: 32),
    );
  }
}
