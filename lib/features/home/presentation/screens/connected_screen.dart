import 'package:flutter/material.dart';
import 'package:soniq/core/theme/app_colors.dart';

class ConnectedDevicesScreen extends StatelessWidget {
  const ConnectedDevicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("DEVICES"), backgroundColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _deviceTile("Studio Pro Headphones", "Connected", true),
          _deviceTile("CarPlay - BMW", "Last used yesterday", false),
          _deviceTile("HomePod Mini", "Not in range", false),
        ],
      ),
    );
  }

  Widget _deviceTile(String name, String status, bool active) {
    return ListTile(
      leading: Icon(Icons.devices, color: active ? AppColors.primaryPurple : Colors.white24),
      title: Text(name, style: TextStyle(color: active ? Colors.white : Colors.white54)),
      subtitle: Text(status, style: const TextStyle(color: Colors.white24)),
      trailing: active ? const Icon(Icons.volume_up, color: AppColors.primaryPurple) : null,
    );
  }
}