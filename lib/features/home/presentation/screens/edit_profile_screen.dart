import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final Color primaryAccent = const Color(0xFF00FFFF); // Neon Cyan
  final Color secondaryAccent = const Color(0xFFB200FF); // Electric Purple

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Cyber deep obsidian base
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text(
          "EDIT PROFILE",
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.white),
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
          const _EditProfileAnimatedBackground(),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 25.0),
              child: Column(
                children: [
                  const SizedBox(height: 30),
                  
                  // 1. Profile Picture Section
                  Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer Pulsing Glow Circle
                        Container(
                          height: 140,
                          width: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [primaryAccent, secondaryAccent],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(color: primaryAccent.withValues(alpha: 0.5), blurRadius: 20, spreadRadius: 2),
                            ],
                          ),
                        ),
                        const CircleAvatar(
                          radius: 65,
                          backgroundColor: Colors.black,
                          child: CircleAvatar(
                            radius: 60,
                            backgroundImage: NetworkImage('https://i.pravatar.cc/300?u=alex_vip'),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text("Use the bottom sheet on the main profile to change image!"),
                                  backgroundColor: secondaryAccent,
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: secondaryAccent,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.black, width: 3),
                                boxShadow: [
                                  BoxShadow(color: secondaryAccent.withValues(alpha: 0.6), blurRadius: 12),
                                ],
                              ),
                              child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      "CHANGE AVATAR",
                      style: TextStyle(color: primaryAccent, fontWeight: FontWeight.w900, letterSpacing: 1),
                    ),
                  ),
                  
                  const SizedBox(height: 30),

                  // 2. Input Fields Section
                  _buildEditField("Full Name", "Alex Henderson", Icons.person_outline),
                  const SizedBox(height: 20),
                  _buildEditField("Email Address", "alex.h@soniq.audio", Icons.email_outlined),
                  const SizedBox(height: 20),
                  _buildEditField("Phone Number", "+1 234 567 890", Icons.phone_android_outlined),
                  const SizedBox(height: 20),
                  
                  // Bio Field (Multi-line)
                  _buildEditField(
                    "Bio", 
                    "Music Producer & Spatial Audio Enthusiast. Living in the soundscapes.", 
                    Icons.history_edu_outlined,
                    maxLines: 3
                  ),

                  const SizedBox(height: 50),

                  // 3. Action Button
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text("Profile Updated Successfully!"),
                          backgroundColor: primaryAccent,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: double.infinity,
                      height: 58,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [secondaryAccent, primaryAccent],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(color: secondaryAccent.withValues(alpha: 0.5), blurRadius: 20, spreadRadius: 2),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          "SAVE CHANGES",
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.white, letterSpacing: 2),
                        ),
                      ),
                    ),
                  ),
                  
                  // Extra padding to ensure everything is scrollable above the keyboard
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper to build premium glass text fields
  Widget _buildEditField(String label, String value, IconData icon, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: primaryAccent.withValues(alpha: 0.2)),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: TextFormField(
                initialValue: value,
                maxLines: maxLines,
                style: const TextStyle(color: Colors.white, fontSize: 15),
                decoration: InputDecoration(
                  prefixIcon: Icon(icon, color: primaryAccent, size: 20),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Background Animation specifically for Edit Profile
class _EditProfileAnimatedBackground extends StatefulWidget {
  const _EditProfileAnimatedBackground();
  @override
  State<_EditProfileAnimatedBackground> createState() => _EditProfileAnimatedBackgroundState();
}

class _EditProfileAnimatedBackgroundState extends State<_EditProfileAnimatedBackground> with TickerProviderStateMixin {
  late AnimationController _vectorController;

  @override
  void initState() {
    super.initState();
    _vectorController = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _vectorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _vectorController,
      builder: (context, child) {
        return Stack(
          children: [
            // Abstract Floating Polygon 1
            Positioned(
              top: -50 + (30 * math.sin(_vectorController.value * math.pi * 2)),
              right: -100 - (20 * math.cos(_vectorController.value * math.pi)),
              child: Transform.rotate(
                angle: _vectorController.value * math.pi,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    color: const Color(0xFF00FFFF).withValues(alpha: 0.05), // Cyan
                    borderRadius: BorderRadius.circular(60),
                  ),
                ),
              ),
            ),
            // Abstract Floating Polygon 2
            Positioned(
              bottom: -150 - (40 * math.sin(_vectorController.value * math.pi)),
              left: -50 + (30 * _vectorController.value),
              child: Transform.rotate(
                angle: -_vectorController.value * math.pi,
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB200FF).withValues(alpha: 0.08), // Purple
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            // Noise overlay
            Container(
              color: Colors.black.withValues(alpha: 0.2),
            ),
          ],
        );
      },
    );
  }
}