import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ViewAllPicksScreen extends StatelessWidget {
  const ViewAllPicksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(backgroundColor: Colors.transparent, title: const Text("All Spatial Picks")),
      body: const Center(child: Text("Full List of Audio", style: TextStyle(color: Colors.white))),
    );
  }
}