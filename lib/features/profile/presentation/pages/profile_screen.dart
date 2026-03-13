import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:soniq/features/auth/presentation/pages/signup_screen.dart';
import 'package:soniq/features/home/presentation/screens/help_center_about_screen.dart';
import 'package:soniq/features/home/presentation/screens/storageDownload_screen.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../home/presentation/screens/edit_profile_screen.dart';
import '../../../home/presentation/screens/subscription_screen.dart';
import '../../../home/presentation/screens/audio_quality_screen.dart';
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final Color primaryAccent = const Color(0xFF00FFFF); // Neon Cyan
  final Color secondaryAccent = const Color(0xFFB200FF); // Electric Purple
  
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        setState(() {
          _profileImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
    if (mounted) Navigator.pop(context); // Close the bottom sheet
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Deep Obsidian base
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "CYBER PROFILE",
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 3, color: Colors.white),
        ),

      ),
      body: Stack(
        children: [
          const _ProfileAnimatedBackground(),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    _buildPremiumHeader(),
                    const SizedBox(height: 40),
            
            // Group 1: Account
            _buildSectionLabel("ACCOUNT SETTINGS"),
            _buildOptionsGroup([
              _optionTile(
                Icons.person_outline,
                "Edit Profile",
                "Change name, bio, and photo",
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen())),
              ),
              _optionTile(
                Icons.workspace_premium,
                "My Subscription",
                "Premium Plan active until 2025",
                trailingColor: AppColors.primaryPurple,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SubscriptionScreen())),
              ),
            ]),

            const SizedBox(height: 25),

            // Group 2: App Experience
            _buildSectionLabel("EXPERIENCE"),
            _buildOptionsGroup([
              _optionTile(
                Icons.high_quality,
                "Audio Quality",
                "Extreme (Lossless Spatial)",
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AudioQualityScreen())),
              ),
              _optionTile(
                Icons.download_for_offline_outlined,
                "Storage & Downloads",
                "4.2 GB used",
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StorageScreen())),
              ),
            ]),

            const SizedBox(height: 25),

            // Group 3: Support
            _buildSectionLabel("SUPPORT"),
            _buildOptionsGroup([
              _optionTile(
                Icons.help_outline,
                "Help Center",
                null,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpCenterScreen())),
              ),
              _optionTile(
                Icons.info_outline,
                "About SONIQ",
                "v2.4.1",
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen())),
              ),
            ]),

            const SizedBox(height: 30),
            
            // Updated Logout Button
            TextButton(
              onPressed: () => _showLogoutDialog(context),
              child: const Text(
                "Log Out",
                style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 120),
          ],
        ),
      ),
    ),
  ),
],
      ),
    );
  }

  Widget _buildPremiumHeader() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: primaryAccent.withValues(alpha: 0.3), width: 1.5),
        boxShadow: [
          BoxShadow(color: primaryAccent.withValues(alpha: 0.1), blurRadius: 30, spreadRadius: -5),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 30.0),
            child: Column(
              children: [
                Stack(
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
                    CircleAvatar(
                      radius: 65,
                      backgroundColor: Colors.black,
                      child: CircleAvatar(
                        radius: 60,
                        backgroundImage: _profileImage != null
                            ? FileImage(_profileImage!) as ImageProvider
                            : const NetworkImage('https://i.pravatar.cc/300?u=alex_vip'),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () => _showImageSourceDialog(context),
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
                          child: const Icon(Icons.edit, color: Colors.white, size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  "Alex Henderson",
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1),
                ),
                const SizedBox(height: 12),

              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5),
      ),
    );
  }

  Widget _buildOptionsGroup(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: primaryAccent.withValues(alpha: 0.2), width: 1),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 15),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Column(children: children),
        ),
      ),
    );
  }

  Widget _optionTile(IconData icon, String title, String? subtitle, {Color? trailingColor, required VoidCallback onTap}) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: primaryAccent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: primaryAccent.withValues(alpha: 0.3)),
        ),
        child: Icon(icon, color: primaryAccent, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 0.5),
      ),
      subtitle: subtitle != null
          ? Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12))
          : null,
      trailing: Icon(
        Icons.chevron_right,
        color: trailingColor ?? primaryAccent.withValues(alpha: 0.5),
        size: 20,
      ),
    );
  }

  // --- LOGOUT DIALOG LOGIC ---
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text(
            "Log Out",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            "Are you sure you want to log out of your SONIQ account?",
            style: TextStyle(color: Colors.white60, fontSize: 14),
          ),
          actions: [
            // Cancel Button
            TextButton(
              onPressed: () => Navigator. of(context).pop(),
              child: const Text("CANCEL", style: TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
                    // Confirm Logout Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
                foregroundColor: Colors.redAccent,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                // 1. Clear local session (Mock)
                debugPrint("User logged out");

                // 2. Navigate to AuthPage and clear entire navigation stack
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const SignUpScreen()),
                  (Route<dynamic> route) => false,
                );
              },
              child: const Text("LOG OUT", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        );
      },
    );
  }

  void _showImageSourceDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.black, // Cyber neon base color
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: primaryAccent.withValues(alpha: 0.2)),
            boxShadow: [
              BoxShadow(color: primaryAccent.withValues(alpha: 0.1), blurRadius: 20),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white30,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Change Profile Photo",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.camera_alt, color: primaryAccent),
                ),
                title: const Text("Camera", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                onTap: () => _pickImage(ImageSource.camera),
              ),
              const SizedBox(height: 10),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: secondaryAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.photo_library, color: secondaryAccent),
                ),
                title: const Text("Phone Gallery", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                onTap: () => _pickImage(ImageSource.gallery),
              ),
              const SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileAnimatedBackground extends StatefulWidget {
  const _ProfileAnimatedBackground();
  @override
  State<_ProfileAnimatedBackground> createState() => _ProfileAnimatedBackgroundState();
}

class _ProfileAnimatedBackgroundState extends State<_ProfileAnimatedBackground> with TickerProviderStateMixin {
  late AnimationController _sparkleController;
  final List<_NeonParticle> _particles = List.generate(40, (index) => _NeonParticle());

  @override
  void initState() {
    super.initState();
    _sparkleController = AnimationController(vsync: this, duration: const Duration(seconds: 15))..repeat();
  }

  @override
  void dispose() {
    _sparkleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _sparkleController,
      builder: (context, child) {
        return Stack(
          children: _particles.map((p) {
            final progress = (_sparkleController.value + p.offset) % 1.0;
            return Positioned(
              left: p.x * MediaQuery.of(context).size.width,
              top: (p.y * MediaQuery.of(context).size.height) - (progress * 150 * p.speed),
              child: Opacity(
                opacity: (math.sin(progress * math.pi).abs() * p.maxOpacity).clamp(0.0, 1.0),
                child: Container(
                  width: p.size,
                  height: p.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.isCyan ? const Color(0xFF00FFFF) : const Color(0xFFB200FF),
                    boxShadow: [
                      BoxShadow(color: (p.isCyan ? const Color(0xFF00FFFF) : const Color(0xFFB200FF)).withValues(alpha: 0.8), blurRadius: p.size * 2),
                    ]
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _NeonParticle {
  final double x = math.Random().nextDouble();
  final double y = math.Random().nextDouble() * 1.5;
  final double size = math.Random().nextDouble() * 3 + 1;
  final double speed = math.Random().nextDouble() * 0.8 + 0.2;
  final double offset = math.Random().nextDouble();
  final double maxOpacity = math.Random().nextDouble() * 0.5 + 0.1;
  final bool isCyan = math.Random().nextBool();
}