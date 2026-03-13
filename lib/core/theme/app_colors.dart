import 'package:flutter/material.dart';

class AppColors {
  // Deeper, richer background
  static const background = Color(0xFF070709);
  // Slightly lighter elevation for cards
  static const surface = Color(0xFF121215);
  // A more vibrant, neon-tinged primary purple
  static const primaryPurple = Color(0xFF8A2BE2);
  // A deeper secondary purple for gradients
  static const secondaryPurple = Color(0xFF4A0E4E);
  // Elegant text colors
  static const textGrey = Color(0xFFA0A0A5);
  // Accents
  static const synthwaveBlue = Color(0xFF00F0FF);
  // Soft glow color
  static const glowPurple = Color(0x338A2BE2);

  // Reusable Premium Gradients
  static const LinearGradient premiumGradient = LinearGradient(
    colors: [Color(0xFF8A2BE2), Color(0xFF4A0E4E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient glassmorphicGradient = LinearGradient(
    colors: [
      Color(0x1AFFFFFF),
      Color(0x05FFFFFF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}