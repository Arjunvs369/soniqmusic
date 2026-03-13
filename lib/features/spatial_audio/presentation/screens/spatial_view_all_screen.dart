import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class SpatialViewAllScreen extends StatelessWidget {
  const SpatialViewAllScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text("Spatial Picks", style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: 10, // Mock count
        itemBuilder: (context, index) => Card(
          color: AppColors.surface,
          margin: const EdgeInsets.only(bottom: 15),
          child: ListTile(
            leading: const Icon(Icons.spatial_audio_off, color: Colors.purple),
            title: Text("Mind Session $index", style: const TextStyle(color: Colors.white)),
            subtitle: const Text("45 min • Refreshing", style: TextStyle(color: Colors.white54)),
            trailing: const Icon(Icons.play_arrow, color: Colors.white),
          ),
        ),
      ),
    );
  }
}