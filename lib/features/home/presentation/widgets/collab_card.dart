import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../screens/collaboration_room_screen.dart';

class CollaborativeRoomCard extends StatelessWidget {
  const CollaborativeRoomCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 50, width: 50,
                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.graphic_eq, color: AppColors.primaryPurple),
              ),
              const SizedBox(width: 15),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Beat Drop Vote: Neon Horizon", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    Text("Started by ProducerK", style: TextStyle(color: Colors.white54, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("👥 +12 users", style: TextStyle(color: Colors.white38)),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryPurple),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const CollaborationRoomScreen()));
                },
                child: const Text("Join Session"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}