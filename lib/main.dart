// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:soniq/features/home/presentation/screens/splash_screen.dart';
import 'app.dart'; // This imports the SoniqApp class from the other file

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set system UI overlay
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  
  // Start the app
  runApp(const SoniqApp());
  // ignore: unused_label
  home: const SoniqSplashScreen();// Start with the splash scre 
}