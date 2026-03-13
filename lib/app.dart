import 'package:flutter/material.dart';
import 'package:soniq/features/home/presentation/screens/splash_screen.dart';
import 'package:soniq/features/onboarding/onboarding_screen.dart';
import 'core/theme/app_colors.dart';
import 'features/auth/presentation/pages/signup_screen.dart';
import 'features/home/presentation/pages/main_shell.dart';
import 'features/player/presentation/pages/now_playing_screen.dart';

class SoniqApp extends StatelessWidget {
  const SoniqApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SONIQ',
      debugShowCheckedModeBanner: false,
      
      // Global Theme Configuration
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        primaryColor: AppColors.primaryPurple,
        fontFamily: 'Inter', // Or 'Outfit' / 'Poppins' for a modern look
        
        // Define default text styles for the app
        textTheme: const TextTheme(
          displayLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          bodyLarge: TextStyle(color: Colors.white),
        ),
        
        // Modernized Switch Theme
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.all(Colors.white),
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return AppColors.primaryPurple;
            return Colors.white10;
          }),
        ),
      ),

      // Route Configuration
      initialRoute: '/splashscreen',
      routes: {
        '/splashscreen': (context) => const SoniqSplashScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/signup': (context) => SignUpScreen(),
        '/main': (context) => MainShell(), // The screen with Bottom Navigation
        '/player': (context) => NowPlayingScreen(),
      },
    );
  }
}