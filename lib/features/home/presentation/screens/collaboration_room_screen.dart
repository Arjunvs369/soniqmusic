import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class CollaborationRoomScreen extends StatelessWidget {
  const CollaborationRoomScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text("Collab Room"),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Center(
            child: Text(
              "Welcome to the Session",
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
          ),
          const SizedBox(height: 20),
          Icon(Icons.mic, size: 80, color: AppColors.primaryPurple),
        ],
      ),
    );
  }
}
