// lib/screens/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import '../services/video_preloader.dart';
import 'login_screen_qr_only.dart';
import 'terms_screen.dart';
import 'matrix_effect.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Preload video (don't await so it won't block navigation)
    unawaited(VideoPreloader().preloadVideo('assets/videos/shutterstock.mp4'));

    // Check terms agreement and navigate accordingly
    Future.delayed(const Duration(seconds: 6), () async {
      if (!mounted) return;
      
      final prefs = await SharedPreferences.getInstance();
      final hasAgreedToTerms = prefs.getBool('agreed_to_terms') ?? false;
      
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => hasAgreedToTerms 
            ? const LoginScreenQROnly() 
            : TermsScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: MatrixEffect(),
    );
  }
}

// Tiny helper to intentionally ignore the Future (Dart <3.0 alternative)
void unawaited(Future<void> f) {}
