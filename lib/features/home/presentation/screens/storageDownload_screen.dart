import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

class StorageScreen extends StatefulWidget {
  const StorageScreen({super.key});

  @override
  State<StorageScreen> createState() => _StorageScreenState();
}

class _StorageScreenState extends State<StorageScreen> with TickerProviderStateMixin {
  final Color primaryAccent = const Color(0xFF00FFFF); // Neon Cyan
  final Color secondaryAccent = const Color(0xFFB200FF); // Electric Purple
  
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  
  // Dummy State Variables
  double _cacheUsedMB = 842.5;
  double _downloadsUsedGB = 3.4;
  bool _isClearingCache = false;
  bool _isWipingDownloads = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }
  
  // Computed values
  double get _totalUsedGB => (_cacheUsedMB / 1024) + _downloadsUsedGB + 1.2; // 1.2GB system
  double get _maxCapacityGB => 64.0;
  double get _usagePercentage => _totalUsedGB / _maxCapacityGB;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Obsidian
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "STORAGE & DOWNLOADS",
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
          const _StorageAnimatedBackground(),
          
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMainStorageDashboard(),
                    const SizedBox(height: 40),
                    const Text(
                      "MANAGE DATA",
                      style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2),
                    ),
                    const SizedBox(height: 16),
                    _buildActionCard(
                      icon: Icons.cleaning_services_rounded,
                      title: "Clear App Cache",
                      subtitle: "${_cacheUsedMB.toStringAsFixed(1)} MB of temporary files",
                      color: primaryAccent,
                      isLoading: _isClearingCache,
                      onTap: _handleClearCache,
                    ),
                    const SizedBox(height: 16),
                    _buildActionCard(
                      icon: Icons.offline_pin_rounded,
                      title: "Remove Offline Downloads",
                      subtitle: "${_downloadsUsedGB.toStringAsFixed(2)} GB of saved music",
                      color: secondaryAccent,
                      isLoading: _isWipingDownloads,
                      onTap: _handleWipeDownloads,
                    ),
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

  Widget _buildMainStorageDashboard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 30,
            spreadRadius: -10,
          )
        ],
      ),
      child: Column(
        children: [
          // Circular progress graphic
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 180,
                width: 180,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: _usagePercentage),
                  duration: const Duration(seconds: 2),
                  curve: Curves.easeOutCirc,
                  builder: (context, value, child) {
                    return CircularProgressIndicator(
                      value: value,
                      strokeWidth: 12,
                      backgroundColor: Colors.white.withValues(alpha: 0.05),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color.lerp(primaryAccent, secondaryAccent, value) ?? primaryAccent,
                      ),
                    );
                  },
                ),
              ),
              // Inner glowing ring
              Container(
                height: 140,
                width: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.4),
                  boxShadow: [
                    BoxShadow(
                      color: primaryAccent.withValues(alpha: 0.2),
                      blurRadius: 40,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "${_totalUsedGB.toStringAsFixed(1)} GB",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Used of ${_maxCapacityGB.toInt()} GB",
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          
          // Breakdown Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
               _storageLegendDot("Cache", "${_cacheUsedMB.toStringAsFixed(0)} MB", primaryAccent),
               _storageLegendDot("Offline", "${_downloadsUsedGB.toStringAsFixed(1)} GB", secondaryAccent),
               _storageLegendDot("System", "1.2 GB", Colors.white38),
            ],
          )
        ],
      ),
    );
  }

  Widget _storageLegendDot(String label, String value, Color color) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: [BoxShadow(color: color, blurRadius: 4)]),
            ),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required bool isLoading,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isLoading ? color.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.1),
                width: isLoading ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: isLoading 
                    ? SizedBox(
                        height: 24, 
                        width: 24, 
                        child: CircularProgressIndicator(color: color, strokeWidth: 2)
                      )
                    : Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.white.withValues(alpha: 0.2)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleClearCache() {
    if (_cacheUsedMB == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Cache is already empty."), backgroundColor: Colors.black));
      return;
    }
    _showConfirmationSheet(
      title: "Clear App Cache?",
      description: "This will remove temporary files and cached images. No downloaded music will be deleted.",
      actionText: "CLEAR CACHE",
      color: primaryAccent,
      onConfirm: () async {
        Navigator.pop(context);
        setState(() => _isClearingCache = true);
        await Future.delayed(const Duration(seconds: 2)); // Dummy processing
        setState(() {
          _cacheUsedMB = 0;
          _isClearingCache = false;
        });
        _showSuccessFlash("Cache cleared successfully");
      },
    );
  }

  void _handleWipeDownloads() {
    if (_downloadsUsedGB == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No offline downloads found."), backgroundColor: Colors.black));
      return;
    }
    _showConfirmationSheet(
      title: "Remove Audio?",
      description: "Are you sure? This will delete all downloaded high-res audio from your device storage.",
      actionText: "DELETE TRACKS",
      color: Colors.redAccent,
      onConfirm: () async {
        Navigator.pop(context);
        setState(() => _isWipingDownloads = true);
        await Future.delayed(const Duration(seconds: 2)); // Dummy processing
        setState(() {
          _downloadsUsedGB = 0;
          _isWipingDownloads = false;
        });
        _showSuccessFlash("Offline downloads removed");
      },
    );
  }

  void _showConfirmationSheet({
    required String title,
    required String description,
    required String actionText,
    required Color color,
    required VoidCallback onConfirm,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFF121212),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border(top: BorderSide(color: color, width: 2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 24),
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              Text(description, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 14, height: 1.5)),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text("CANCEL", style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onConfirm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(actionText, style: const TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showSuccessFlash(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.greenAccent),
            const SizedBox(width: 12),
            Text(message, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: const Color(0xFF1A1A1A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
      ),
    );
  }
}

// Background Animation for Storage
class _StorageAnimatedBackground extends StatefulWidget {
  const _StorageAnimatedBackground();
  @override
  State<_StorageAnimatedBackground> createState() => _StorageAnimatedBackgroundState();
}

class _StorageAnimatedBackgroundState extends State<_StorageAnimatedBackground> with TickerProviderStateMixin {
  late AnimationController _vectorController;

  @override
  void initState() {
    super.initState();
    _vectorController = AnimationController(vsync: this, duration: const Duration(seconds: 15))..repeat();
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
            // Floating Data Node 1
            Positioned(
              top: MediaQuery.of(context).size.height * 0.1 + (20 * math.sin(_vectorController.value * math.pi * 2)),
              left: -50,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [const Color(0xFF00FFFF).withValues(alpha: 0.1), Colors.transparent],
                  ),
                ),
              ),
            ),
            // Floating Data Node 2
            Positioned(
              bottom: MediaQuery.of(context).size.height * 0.2 - (30 * math.cos(_vectorController.value * math.pi * 2)),
              right: -100,
              child: Container(
                width: 350,
                height: 350,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [const Color(0xFFB200FF).withValues(alpha: 0.15), Colors.transparent],
                  ),
                ),
              ),
            ),
            // Data Grid Overlay Matrix
            Positioned.fill(
              child: CustomPaint(
                painter: _GridPainter(progress: _vectorController.value),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GridPainter extends CustomPainter {
  final double progress;
  _GridPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.02)
      ..strokeWidth = 1;

    const double spacing = 40.0;
    
    // Draw vertical lines sliding down
    final double offsetVert = (progress * spacing) % spacing;
    for (double i = offsetVert; i < size.width; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }

    // Draw horizontal lines sliding right
    final double offsetHoriz = (progress * spacing) % spacing;
    for (double i = offsetHoriz; i < size.height; i += spacing) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => true;
}