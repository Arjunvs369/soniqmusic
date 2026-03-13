import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

class AudioQualityScreen extends StatefulWidget {
  const AudioQualityScreen({super.key});

  @override
  State<AudioQualityScreen> createState() => _AudioQualityScreenState();
}

class _AudioQualityScreenState extends State<AudioQualityScreen> {
  String selectedQuality = "Extreme";

  final Color accentCyan = const Color(0xFF00E5FF);
  final Color accentBlue = const Color(0xFF2979FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Deep Obsidian base
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "AUDIO QUALITY",
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 3, color: Colors.white),
        ),
      ),
      body: Stack(
        children: [
          const _AudioAnimatedBackground(),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    const Text(
                      "STREAMING QUALITY",
                      style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2),
                    ),
                    const SizedBox(height: 15),
                    _buildQualityCard("Low", "Data saver mode (96 kbps)", Icons.data_saver_on),
                    const SizedBox(height: 12),
                    _buildQualityCard("Normal", "Standard quality (160 kbps)", Icons.audiotrack),
                    const SizedBox(height: 12),
                    _buildQualityCard("High", "High fidelity (320 kbps)", Icons.hd),
                    const SizedBox(height: 12),
                    _buildQualityCard("Extreme", "Lossless Spatial (Recommended)", Icons.surround_sound),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQualityCard(String title, String sub, IconData icon) {
    bool isSelected = selectedQuality == title;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedQuality = title;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: isSelected ? accentCyan.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? accentCyan.withValues(alpha: 0.6) : Colors.white.withValues(alpha: 0.1),
            width: isSelected ? 1.5 : 1.0,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: accentCyan.withValues(alpha: 0.2), blurRadius: 20, spreadRadius: -5)]
              : [],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected ? accentCyan.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: isSelected ? accentCyan : Colors.white70,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white70,
                            fontSize: 16,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          sub,
                          style: TextStyle(
                            color: isSelected ? Colors.white60 : Colors.white38,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: accentCyan,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: accentCyan.withValues(alpha: 0.5), blurRadius: 10),
                        ],
                      ),
                      child: const Icon(Icons.check, color: Colors.black, size: 16),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AudioAnimatedBackground extends StatefulWidget {
  const _AudioAnimatedBackground();
  @override
  State<_AudioAnimatedBackground> createState() => _AudioAnimatedBackgroundState();
}

class _AudioAnimatedBackgroundState extends State<_AudioAnimatedBackground> with TickerProviderStateMixin {
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _waveController,
      builder: (context, child) {
        return Stack(
          children: [
            _buildOrb(
              top: -100 + (50 * _waveController.value),
              left: -50 - (30 * _waveController.value),
              color: const Color(0xFF00E5FF).withValues(alpha: 0.15),
              size: 400,
            ),
            _buildOrb(
              bottom: -50 - (40 * _waveController.value),
              right: -100 + (50 * _waveController.value),
              color: const Color(0xFF2979FF).withValues(alpha: 0.15),
              size: 500,
            ),
            _buildOrb(
              top: 200 + (100 * math.sin(_waveController.value * math.pi)),
              left: MediaQuery.of(context).size.width / 2 - 150,
              color: const Color(0xFFB200FF).withValues(alpha: 0.1),
              size: 300,
            ),
            // Noise overlay to make it look like premium frosted glass / studio acoustic foam
            Container(
              color: Colors.black.withValues(alpha: 0.4),
            ),
          ],
        );
      },
    );
  }

  Widget _buildOrb({double? top, double? left, double? right, double? bottom, required Color color, required double size}) {
    return Positioned(
      top: top, left: left, right: right, bottom: bottom,
      child: Container(
        width: size, height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, Colors.transparent]),
        ),
      ),
    );
  }
}