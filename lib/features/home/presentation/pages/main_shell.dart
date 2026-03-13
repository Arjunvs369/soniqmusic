import 'package:flutter/material.dart';
import 'package:soniq/features/home/presentation/pages/home_screen.dart';
import 'package:soniq/features/library/presentation/pages/library_page.dart';
import 'package:soniq/features/profile/presentation/pages/profile_screen.dart';
import 'package:soniq/features/search/presentation/pages/search_screen.dart';
import '../../../../core/theme/app_colors.dart';

class MainShell extends StatefulWidget {
  @override
  _MainShellState createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _selectedIndex,
        children: [SoniqPremiumScreen(), SearchScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColors.background,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color.fromARGB(255, 209, 196, 10),
        unselectedItemColor: Colors.white38,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'HOME'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'SEARCH'),

          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'PROFILE'),
        ],
      ),
    );
  }
}
