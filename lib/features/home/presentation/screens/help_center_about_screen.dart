import 'dart:ui';
import 'package:flutter/material.dart';
import 'ai_chat_screen.dart';

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))..forward();
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Obsidian
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "SUPPORT HUB",
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          const _HelpAnimatedBackground(),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "How can we help you?",
                      style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, height: 1.2),
                    ),
                    const SizedBox(height: 16),
                    const Text("CONTACT OPTIONS", style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildContactCard(Icons.smart_toy_rounded, "AI Assist", "24/7 Support", const Color(0xFF00FFFF))),
                      ],
                    ),
                    const SizedBox(height: 40),
                    const Text("FREQUENTLY ASKED", style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2)),
                    const SizedBox(height: 16),
                    _buildFaqItem("How do I change my audio quality?", "You can change your streaming and download quality by visiting the 'Audio Quality' settings in your profile. Higher quality uses more data.", true),
                    const SizedBox(height: 12),
                    _buildFaqItem("Where are my downloaded tracks?", "All offline tracks are found under the 'Downloads' section in your Library tab. You can manage their storage from the Profile settings.", false),
                    const SizedBox(height: 12),
                    _buildFaqItem("Can I sync across multiple devices?", "Yes, Soniq matches your library across all devices logged into the same account.", false),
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



  Widget _buildContactCard(IconData icon, String title, String subtitle, Color glowColor) {
    return GestureDetector(
      onTap: () {
        if (title == "AI Assist") {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context, anim, secAnim) => const AIChatScreen(),
              transitionsBuilder: (context, anim, secAnim, child) => FadeTransition(opacity: anim, child: child),
            ),
          );
          return;
        }
        // ... (rest of the logic for other contact cards if any)
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: glowColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: glowColor, size: 28),
                ),
                const SizedBox(height: 20),
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer, bool expanded) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: ExpansionTile(
              initiallyExpanded: expanded,
              iconColor: Colors.white,
              collapsedIconColor: Colors.white38,
              title: Text(question, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
              childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 20),
              children: [
                Text(answer, style: const TextStyle(color: Colors.white54, fontSize: 13, height: 1.5)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HelpAnimatedBackground extends StatefulWidget {
  const _HelpAnimatedBackground();
  @override
  State<_HelpAnimatedBackground> createState() => _HelpAnimatedBackgroundState();
}

class _HelpAnimatedBackgroundState extends State<_HelpAnimatedBackground> with TickerProviderStateMixin {
  late AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bgController,
      builder: (context, child) {
        return Stack(
          children: [
            Positioned(
              top: MediaQuery.of(context).size.height * 0.1,
              right: -MediaQuery.of(context).size.width * 0.5 + (50 * _bgController.value),
              child: Container(
                width: MediaQuery.of(context).size.width * 1.5,
                height: MediaQuery.of(context).size.width * 1.5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [const Color(0xFF00FFFF).withValues(alpha: 0.1), Colors.transparent],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -100 + (30 * _bgController.value),
              left: -50,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [const Color(0xFFC5A059).withValues(alpha: 0.08), Colors.transparent],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Obsidian
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "ABOUT",
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // Elegant dark geometric background
          Positioned.fill(
            child: Opacity(
              opacity: 0.3,
              child: Image.network("https://images.unsplash.com/photo-1614850523459-c2f4c699c52e?q=80&w=1000", fit: BoxFit.cover),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
              child: Container(color: Colors.black.withValues(alpha: 0.5)),
            ),
          ),
          SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Icon Container
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFB200FF).withValues(alpha: 0.2),
                          blurRadius: 40,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.graphic_eq_rounded, size: 60, color: Colors.white),
                  ),
                  const SizedBox(height: 32),
                  const Text("S O N I Q", style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: 10)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text("v2.4.1 Premium Build", style: TextStyle(color: Colors.white70, fontSize: 13)),
                  ),
                  const SizedBox(height: 60),
                  
                  // Footer Links
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildLinkText(context, "Terms of Service"),
                      const Text("  •  ", style: TextStyle(color: Colors.white24)),
                      _buildLinkText(context, "Privacy Policy"),
                      const Text("  •  ", style: TextStyle(color: Colors.white24)),
                      _buildLinkText(context, "Licenses"),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text("© 2026 SONIQ Spatial Audio Ltd.", style: TextStyle(color: Colors.white38, fontSize: 12)),
                  const Text("All rights reserved.", style: TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkText(BuildContext context, String text) {
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (ctx) => Center(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: const Color(0xFF121212),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 30)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(text, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 20),
                    Container(
                      height: 300,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.02),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                      ),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Text(
                          "This is a simulated secure document for $text.\n\n"
                          "1. Introduction\nWelcome to Soniq. This document forms a binding agreement.\n\n"
                          "2. Definitions\n'User' refers to you. 'Service' refers to Soniq Premium.\n\n"
                          "3. Data Usage\nWe process audio streams at high bandwidth. Ensure your data plan covers this.\n\n"
                          "4. Liability\nSoniq is not liable for ear damage caused by extreme volume. Please listen responsibly.\n\n"
                          "5. Contact\nFor questions, refer to our Support Hub.\n\n" * 3,
                          style: const TextStyle(color: Colors.white54, fontSize: 13, height: 1.6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text("I UNDERSTAND", style: TextStyle(color: Color(0xFF00FFFF), fontWeight: FontWeight.w900, letterSpacing: 2)),
                    )
                  ],
                ),
              ),
            ),
          ),
        );
      },
      child: Text(
        text,
        style: const TextStyle(color: Colors.white70, decoration: TextDecoration.underline, fontSize: 13),
      ),
    );
  }
}