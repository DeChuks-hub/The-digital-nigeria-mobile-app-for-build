// screens/login_screen_qr_only.dart
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'scan_qr_screen.dart';
import '../widgets/video_background.dart';

// Auth + caching helpers
import '../utils/token_manager.dart';
import '../utils/cache_service.dart';
import '../services/prefetch_service.dart';
import '../data/exhibitors_service.dart';
import '../data/live_feeds_service.dart';

class LoginScreenQROnly extends HookWidget {
  const LoginScreenQROnly({Key? key}) : super(key: key);

// screens/login_screen_qr_only.dart  (only the changed parts)

  Future<void> _handleLogin(BuildContext context) async {
    // 1) Scan QR and perform login; expect a map { token: "...", user: {...} }
    final auth = await Navigator.push<Map<String, dynamic>?>(
      context,
      MaterialPageRoute(builder: (_) => ScanQRScreen()),
    );

    if (auth == null || auth['token'] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login cancelled or invalid QR')),
      );
      return;
    }

    final token = auth['token'] as String;
    final user   = (auth['user'] as Map?) ?? const {};
    final userId = (user['id'] ?? user['profile_id'] ?? '').toString();

    // 🔊 DEBUG PRINTS
    debugPrint('[LOGIN] token len=${token.length} head=${token.substring(0, math.min(6, token.length))}...');
    debugPrint('[LOGIN] userId=$userId payloadKeys=${user.keys.toList()}');

    // 2) Save token + user data (your TokenManager wants token + userId)
    await TokenManager.saveToken(token, userId);
    await TokenManager.saveUserData(Map<String, dynamic>.from(user));

    // quick read-back to prove it saved
    final saved = await TokenManager.getToken();
    debugPrint('[LOGIN] saved token? ${saved != null}');

    // 3) Show blocking loader that prefetches + caches
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: _CachingOverlay(token: '',),
      ),
    );

    // 4) Go to Home
    if (context.mounted) {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final buttonScale = useState(1.0);

    const primaryGreen = Color(0xFF00A651);
    const darkGreen = Color(0xFF006837);
    const white = Color(0xFFFFFFFF);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const Positioned.fill(
            child: VideoBackground(
              videoPath: 'assets/videos/shutterstock.mp4',
              opacity: 1.0,
            ),
          ),
          Positioned.fill(child: Container(color: Colors.black.withOpacity(0.50))),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),

                    // — logo —
                    TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 800),
                      tween: Tween(begin: 0.0, end: 1.0),
                      curve: Curves.easeOutBack,
                      builder: (context, value, child) {
                        final v = value.clamp(0.0, 1.0);
                        return Transform.scale(
                          scale: v,
                          child: Opacity(
                            opacity: v,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                TweenAnimationBuilder<double>(
                                  duration: const Duration(milliseconds: 2000),
                                  tween: Tween(begin: 0.0, end: 1.0),
                                  curve: Curves.easeInOut,
                                  builder: (context, glow, child) {
                                    return Container(
                                      width: 160, height: 160,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: primaryGreen.withOpacity((0.3 + glow * 0.4).clamp(0, 1)),
                                          width: 2 + glow,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: primaryGreen.withOpacity((0.2 + glow * 0.3).clamp(0, 1)),
                                            blurRadius: 20 + glow * 10,
                                            spreadRadius: 5 + glow * 5,
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                                Image.asset(
                                  'assets/images/digitalnigeria.png',
                                  width: 140,
                                  height: 140,
                                  fit: BoxFit.contain,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 50),

                    // — titles —
                    TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 1000),
                      tween: Tween(begin: 0.0, end: 1.0),
                      curve: Curves.easeOut,
                      builder: (context, value, child) {
                        final v = value.clamp(0.0, 1.0);
                        return Transform.translate(
                          offset: Offset(0, 30 * (1 - v)),
                          child: Opacity(
                            opacity: v,
                            child: Column(
                              children: [
                                Text(
                                  'DIGITAL NIGERIA INTERNATIONAL CONFERENCE',
                                  style: GoogleFonts.inter(
                                    fontSize: 38,
                                    fontWeight: FontWeight.w900,
                                    color: white,
                                    letterSpacing: 3,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.6),
                                        blurRadius: 25,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 30),
                                Text(
                                  'Connect • Collaborate • Innovate',
                                  style: GoogleFonts.inter(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: white.withOpacity(0.95),
                                    letterSpacing: 1.5,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.7),
                                        blurRadius: 20,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 20),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.4),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: white.withOpacity(0.2),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Text(
                                    'Join thousands of tech leaders, innovators,\n'
                                        'and change-makers shaping the future\n'
                                        'of digital transformation in Nigeria',
                                    style: GoogleFonts.inter(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w400,
                                      color: white.withOpacity(0.9),
                                      height: 1.6,
                                      letterSpacing: 0.3,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 70),

                    // — Scan button —
                    TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 1400),
                      tween: Tween(begin: 0.0, end: 1.0),
                      curve: Curves.easeOut,
                      builder: (context, value, child) {
                        final v = value.clamp(0.0, 1.0);
                        return Transform.scale(
                          scale: v * buttonScale.value,
                          child: Opacity(
                            opacity: v,
                            child: GestureDetector(
                              onTapDown: (_) => buttonScale.value = 0.95,
                              onTapUp: (_) => buttonScale.value = 1.0,
                              onTapCancel: () => buttonScale.value = 1.0,
                              onTap: () => _handleLogin(context),
                              child: Container(
                                width: size.width * 0.75,
                                height: 70,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [primaryGreen, darkGreen],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(35),
                                  boxShadow: [
                                    BoxShadow(
                                      color: primaryGreen.withOpacity(0.7),
                                      blurRadius: 30,
                                      spreadRadius: 8,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.qr_code_scanner, color: white, size: 32),
                                    SizedBox(width: 16),
                                    Text(
                                      'SCAN QR CODE',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color: white,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 80),

                    // — footer —
                    TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 1600),
                      tween: Tween(begin: 0.0, end: 1.0),
                      curve: Curves.easeOut,
                      builder: (context, value, child) {
                        final v = value.clamp(0.0, 1.0);
                        return Opacity(
                          opacity: v,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: const [
                              _FeatureItem(icon: Icons.schedule, label: 'Live\nAgenda'),
                              _FeatureItem(icon: Icons.people, label: 'Network'),
                              _FeatureItem(icon: Icons.campaign, label: 'Updates'),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 50),
                    TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 1800),
                      tween: Tween(begin: 0.0, end: 1.0),
                      curve: Curves.easeOut,
                      builder: (context, value, child) {
                        final v = value.clamp(0.0, 1.0);
                        return Opacity(
                          opacity: v,
                          child: Column(
                            children: [
                              const Text(
                                '© 2025 Digital Nigeria International Conference',
                                style: TextStyle(fontSize: 13, color: Colors.white70),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Event Organizer: Brevity Anderson',
                                style: TextStyle(fontSize: 13, color: Colors.white70),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Powered by NITDA',
                                style: TextStyle(fontSize: 13, color: Colors.white70),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FeatureItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 75, height: 75,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.5),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF00A651).withOpacity(0.5), width: 2.5),
            boxShadow: [BoxShadow(color: const Color(0xFF00A651).withOpacity(0.3), blurRadius: 20, spreadRadius: 3)],
          ),
          child: Icon(icon, color: Colors.white, size: 34),
        ),
        const SizedBox(height: 14),
        Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
        ),
      ],
    );
  }
}

/// Blocking loader that also runs the prefetch job
class _CachingOverlay extends StatefulWidget {
  final String token;
  const _CachingOverlay({Key? key, required this.token}) : super(key: key);

  @override
  State<_CachingOverlay> createState() => _CachingOverlayState();
}

class _CachingOverlayState extends State<_CachingOverlay> {
  String _status = 'Preparing…';

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    try {
      setState(() => _status = 'Fetching agenda…');
      final agendas = await PrefetchService.fetchAgendas(token: widget.token);

      setState(() => _status = 'Caching agenda…');
      await CacheService.saveJson('cached_agendas', agendas);

      setState(() => _status = 'Fetching speakers…');
      final speakers = await PrefetchService.fetchSpeakers(token: widget.token);

      setState(() => _status = 'Caching speakers…');
      await CacheService.saveJson('cached_speakers', speakers);

      setState(() => _status = 'Fetching exhibitors…');
      await ExhibitorsService.fetchExhibitors(forceRefresh: true);

      setState(() => _status = 'Fetching live feeds…');
      await LiveFeedsService.fetchLiveFeeds(forceRefresh: true);

      await CacheService.saveString('cache_timestamp', DateTime.now().toIso8601String());
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Prefetch failed: $e')),
        );
      }
    } finally {
      if (mounted) Navigator.pop(context); // close the dialog
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.85),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: Color(0xFF00A651)),
          const SizedBox(height: 16),
          Text(_status, style: GoogleFonts.inter(color: Colors.white)),
          const SizedBox(height: 4),
          Text('This only runs once per login.',
              style: GoogleFonts.inter(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}
