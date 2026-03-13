import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import 'room_detail_screen.dart';

class CollaborativeRoomsListScreen extends StatelessWidget {
  const CollaborativeRoomsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Active Rooms"),
        backgroundColor: Colors.transparent,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: 5,
        separatorBuilder: (_, __) => const SizedBox(height: 15),
        itemBuilder: (context, index) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                const CircleAvatar(backgroundColor: Colors.white10, child: Icon(Icons.group)),
                const SizedBox(width: 15),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Room Alpha", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      Text("8 Members Active", style: TextStyle(color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RoomDetailScreen(roomName: "Room Alpha"))),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryPurple),
                  child: const Text("Join"),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}