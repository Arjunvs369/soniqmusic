import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class RoomDetailScreen extends StatelessWidget {
  final String roomName;
  const RoomDetailScreen({super.key, required this.roomName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(backgroundColor: Colors.transparent, title: Text(roomName)),
      body: Column(
        children: [
          const Expanded(
            child: Center(
              child: Icon(Icons.graphic_eq, size: 100, color: Colors.purpleAccent),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(onPressed: () {}, icon: const Icon(Icons.mic, color: Colors.white)),
                IconButton(onPressed: () {}, icon: const Icon(Icons.volume_up, color: Colors.white)),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.call_end, color: Colors.red)),
              ],
            ),
          )
        ],
      ),
    );
  }
}