import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';  // ✅ Added for persistence
import 'dart:math' as math;
import 'dart:ui';
import '../widgets/fixed_bottom_nav.dart';
import '../utils/token_manager.dart';
import '../widgets/video_background.dart';

/// 👤 Digital Nigeria 2025 - Ultra Animated Profile Screen
class ProfileScreen extends HookWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Brand Colors
    const primaryGreen = Color(0xFF00A651);
    const darkGreen = Color(0xFF006837);
    const accentGold = Color(0xFFFDB913);
    const navyBlue = Color(0xFF1A1F3A);
    const lightGrey = Color(0xFFF5F5F5);
    const pureWhite = Color(0xFFFFFFFF);
    const textDark = Color(0xFF2D2D2D);
    
    // Animation controllers
    final parallaxCtrl = useAnimationController(duration: const Duration(milliseconds: 3000))..repeat(reverse: true);
    final carouselCtrl = useAnimationController(duration: const Duration(milliseconds: 2500))..repeat(reverse: true);
    final pulseCtrl = useAnimationController(duration: const Duration(milliseconds: 1800))..repeat(reverse: true);
    final wormholeCtrl = useAnimationController(duration: const Duration(milliseconds: 4000))..repeat();
    
    // Entrance animations - EXTREMELY OBVIOUS
    final fadeController = useAnimationController(
      duration: const Duration(milliseconds: 1500), // INCREASED from 800ms
    );
    
    final slideController = useAnimationController(
      duration: const Duration(milliseconds: 1200), // INCREASED from 600ms
    );
    
    // State
    final isNetworkingVisible = useState(true);
    final sessionReminders = useState(true);
    final hoveredIdx = useState<int?>(null);
    
    // ✅ Load real user data from TokenManager
    final userData = useState<Map<String, dynamic>?>(null);
    final isLoading = useState(true);
    
    useEffect(() {
      void loadUserData() async {
        final data = await TokenManager.getUserData();
        
        // Build full_name from firstname and lastname (API uses these field names)
        if (data != null && data['full_name'] == null) {
          final firstName = data['firstname']?.toString() ?? data['first_name']?.toString() ?? '';
          final lastName = data['lastname']?.toString() ?? data['last_name']?.toString() ?? '';
          if (firstName.isNotEmpty || lastName.isNotEmpty) {
            data['full_name'] = '$firstName $lastName'.trim();
          }
        }
        
        userData.value = data ?? {
          'full_name': 'Guest User',
          'email': 'guest@digitalnigeria.gov.ng',
          'tier': 'Standard',
          'qr_code': 'NO_QR_CODE',
        };
        
        print('ProfileScreen: Loaded user data: ${userData.value}');
        print('ProfileScreen: Display name: ${userData.value?["full_name"]}');
        
        // ✅ Load saved preferences
        final prefs = await SharedPreferences.getInstance();
        isNetworkingVisible.value = prefs.getBool('networking_visible') ?? true;
        sessionReminders.value = prefs.getBool('session_reminders') ?? true;
        
        isLoading.value = false;
      }
      
      loadUserData();
      fadeController.forward();
      slideController.forward();
      return null;
    }, []);
    
    // Show loading state while fetching data
    if (isLoading.value || userData.value == null) {
      return const Scaffold(
        backgroundColor: lightGrey,
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(primaryGreen),
          ),
        ),
      );
    }
    
    return Scaffold(
      backgroundColor: lightGrey,
      body: FadeTransition(
        opacity: fadeController,
        child: Stack(
          children: [
            // Video Background - TODO: Uncomment when video file is available
            // const VideoBackground(
            //   videoPath: 'assets/videos/shutterstock.mov',
            //   opacity: 0.2,
            // ),
            SafeArea(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
              // Ultra-Enhanced Header with Wormhole Background
              SliverToBoxAdapter(
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, -1.5), // MUCH MORE DRAMATIC - was -0.5
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: slideController,
                    curve: Curves.elasticOut, // CHANGED to bouncy curve
                  )),
                  child: AnimatedBuilder(
                    animation: Listenable.merge([parallaxCtrl, pulseCtrl, wormholeCtrl]),
                    builder: (ctx, _) {
                      final pv = parallaxCtrl.value;
                  final pulse = pulseCtrl.value;
                  final wh = wormholeCtrl.value;
                  return Container(
                    height: 280,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color.lerp(primaryGreen, darkGreen, pv * 0.5)!, 
                          Color.lerp(primaryGreen, accentGold, math.sin(wh * math.pi) * 0.15)!, 
                          Color.lerp(darkGreen, primaryGreen, pv * 0.3)!
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(color: primaryGreen.withOpacity(0.4 + pulse * 0.3), blurRadius: 25, offset: Offset(0, 8)),
                        BoxShadow(color: accentGold.withOpacity(0.2), blurRadius: 40, offset: Offset(0, 12)),
                      ],
                    ),
                    child: CustomPaint(
                      painter: _ProfileWormholePainter(wh, primaryGreen, accentGold),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 0.5, sigmaY: 0.5),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                              // 3D Animated Profile Photo with Progress Ring
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Progress Ring
                                  CustomPaint(
                                    size: Size(140, 140),
                                    painter: _ProgressRingPainter(
                                      progress: 0.85 + pulse * 0.1,
                                      primaryColor: accentGold,
                                      accentColor: pureWhite,
                                      strokeWidth: 4,
                                    ),
                                  ),
                                  // Profile Photo Container
                                  Transform(
                                    transform: Matrix4.identity()
                                      ..setEntry(3, 2, 0.001)
                                      ..rotateY(math.sin(pv * math.pi) * 0.15)
                                      ..rotateX(math.cos(pv * math.pi * 0.7) * 0.1),
                                    child: Container(
                                      width: 120,
                                      height: 120,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            pureWhite.withOpacity(0.3),
                                            pureWhite.withOpacity(0.15),
                                          ],
                                        ),
                                        boxShadow: [
                                          BoxShadow(color: pureWhite.withOpacity(0.4), blurRadius: 20, offset: Offset(-4, -4)),
                                          BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20, offset: Offset(4, 4)),
                                        ],
                                      ),
                                      child: Center(
                                        child: Transform.scale(
                                          scale: 1.0 + math.sin(pulse * math.pi) * 0.05,
                                          child: Text(
                                            (userData.value?['full_name']?.toString() ?? 'Guest').split(' ').map((n) => n.isNotEmpty ? n[0] : '').join(),
                                            style: GoogleFonts.inter(
                                              fontSize: 42,
                                              fontWeight: FontWeight.w900,
                                              color: pureWhite,
                                              letterSpacing: 2,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Tier Badge
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Transform.scale(
                                      scale: 1.0 + pulse * 0.06,
                                      child: Container(
                                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [accentGold, Color(0xFFFFD700)],
                                          ),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: pureWhite, width: 3),
                                          boxShadow: [
                                            BoxShadow(color: accentGold.withOpacity(0.6), blurRadius: 12, spreadRadius: 1),
                                          ],
                                        ),
                                        child: Text(
                                          userData.value?['tier']?.toString() ?? 'Standard',
                                          style: GoogleFonts.inter(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900,
                                            color: navyBlue,
                                            letterSpacing: 1,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              // Name with ShaderMask
                              ShaderMask(
                                shaderCallback: (bounds) => LinearGradient(
                                  colors: [
                                    pureWhite,
                                    Color.lerp(pureWhite, accentGold, math.sin(wh * math.pi * 2) * 0.3)!,
                                    pureWhite,
                                  ],
                                  stops: [0.0, 0.5 + math.sin(wh * math.pi) * 0.3, 1.0],
                                ).createShader(bounds),
                                child: Text(
                                  userData.value?['full_name']?.toString() ?? 'Guest User',
                                  style: GoogleFonts.inter(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    color: pureWhite,
                                    letterSpacing: 1.5,
                                    shadows: [
                                      Shadow(color: Colors.black.withOpacity(0.3), blurRadius: 8, offset: Offset(2, 2)),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              // Email
                              Opacity(
                                opacity: 0.85 + pulse * 0.15,
                                child: Text(
                                  userData.value?['email']?.toString() ?? '',
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: pureWhite.withOpacity(0.95),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              // Tier Badge
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.star, size: 14, color: accentGold.withOpacity(0.9)),
                                  SizedBox(width: 6),
                                  Text(
                                    '${userData.value?['tier']?.toString() ?? 'Standard'} Tier',
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      color: accentGold.withOpacity(0.9),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
                },
              ),
                ),
            ),
            
            // Content Section
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // User Info Card
                  AnimatedBuilder(
                    animation: Listenable.merge([carouselCtrl, pulseCtrl]),
                    builder: (_, __) {
                      final cv = carouselCtrl.value;
                      final pulse = pulseCtrl.value;
                      final parallaxOffset = math.sin(cv * math.pi) * 2;
                      
                      return Transform.translate(
                        offset: Offset(parallaxOffset, 0),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            color: lightGrey,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(color: Colors.white.withOpacity(0.9), blurRadius: 15, offset: Offset(-6, -6)),
                              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 15, offset: Offset(6, 6)),
                              BoxShadow(color: primaryGreen.withOpacity(0.1 + pulse * 0.05), blurRadius: 25),
                            ],
                          ),
                          child: Container(
                            margin: EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: pureWhite,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [primaryGreen.withOpacity(0.2), primaryGreen.withOpacity(0.1)],
                                          ),
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                        child: Icon(Icons.person, color: primaryGreen, size: 24),
                                      ),
                                      SizedBox(width: 14),
                                      Text(
                                        'Contact Information',
                                        style: GoogleFonts.inter(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                          color: navyBlue,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 20),
                                  _buildInfoRow(Icons.email, 'Email', userData.value?['email']?.toString() ?? 'N/A', primaryGreen),
                                  SizedBox(height: 14),
                                  _buildInfoRow(Icons.star, 'Tier', userData.value?['tier']?.toString() ?? 'Standard', accentGold),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  
                  // ✅ QR Code Card
                  if (userData.value?['qr_code'] != null && userData.value!['qr_code'].toString() != 'NO_QR_CODE')
                    AnimatedBuilder(
                      animation: Listenable.merge([carouselCtrl, pulseCtrl]),
                      builder: (_, __) {
                        final cv = carouselCtrl.value;
                        final pulse = pulseCtrl.value;
                        final parallaxOffset = math.sin(cv * math.pi + 0.5) * 2;
                        
                        return Transform.translate(
                          offset: Offset(parallaxOffset, 0),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 20),
                            decoration: BoxDecoration(
                              color: lightGrey,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(color: Colors.white.withOpacity(0.9), blurRadius: 15, offset: Offset(-6, -6)),
                                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 15, offset: Offset(6, 6)),
                                BoxShadow(color: primaryGreen.withOpacity(0.1 + pulse * 0.05), blurRadius: 25),
                              ],
                            ),
                            child: Container(
                              margin: EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: pureWhite,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  children: [
                                    // QR Code Header
                                    Row(
                                      children: [
                                        Container(
                                          padding: EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [primaryGreen.withOpacity(0.2), primaryGreen.withOpacity(0.1)],
                                            ),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Icon(Icons.qr_code_2, color: primaryGreen, size: 22),
                                        ),
                                        SizedBox(width: 14),
                                        Text(
                                          'My QR Code',
                                          style: GoogleFonts.inter(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                            color: navyBlue,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 20),
                                    // QR Code Display with animation
                                    Container(
                                      padding: EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        color: pureWhite,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: primaryGreen.withOpacity(0.3 + pulse * 0.2),
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: primaryGreen.withOpacity(0.15 + pulse * 0.1),
                                            blurRadius: 20,
                                            spreadRadius: 2,
                                          ),
                                        ],
                                      ),
                                      child: QrImageView(
                                        data: userData.value!['qr_code'].toString(),
                                        version: QrVersions.auto,
                                        size: 200,
                                        backgroundColor: pureWhite,
                                        eyeStyle: QrEyeStyle(
                                          eyeShape: QrEyeShape.square,
                                          color: navyBlue,
                                        ),
                                        dataModuleStyle: QrDataModuleStyle(
                                          dataModuleShape: QrDataModuleShape.square,
                                          color: navyBlue,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 16),
                                    // Scan to Connect Label with animation
                                    Opacity(
                                      opacity: 0.7 + pulse * 0.3,
                                      child: Text(
                                        '📱 Scan to Connect',
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: primaryGreen,
                                          letterSpacing: 0.5,
                                        ),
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
                  
                  // Networking Visibility Toggle Card
                  AnimatedBuilder(
                    animation: Listenable.merge([carouselCtrl, pulseCtrl]),
                    builder: (_, __) {
                      final cv = carouselCtrl.value;
                      final pulse = pulseCtrl.value;
                      final parallaxOffset = math.sin((0.3) + (cv * math.pi)) * 2;
                      
                      return MouseRegion(
                        onEnter: (_) => hoveredIdx.value = 0,
                        onExit: (_) => hoveredIdx.value = null,
                        child: Transform.translate(
                          offset: Offset(parallaxOffset, 0),
                          child: Transform.scale(
                            scale: hoveredIdx.value == 0 ? 1.01 : 1.0,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 20),
                              decoration: BoxDecoration(
                                color: lightGrey,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(color: Colors.white.withOpacity(0.9), blurRadius: hoveredIdx.value == 0 ? 18 : 15, offset: Offset(-6, -6)),
                                  BoxShadow(color: Colors.black.withOpacity(hoveredIdx.value == 0 ? 0.12 : 0.1), blurRadius: hoveredIdx.value == 0 ? 18 : 15, offset: Offset(6, 6)),
                                  BoxShadow(color: accentGold.withOpacity(0.15 + pulse * 0.1), blurRadius: 25),
                                ],
                              ),
                              child: Container(
                                margin: EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: pureWhite,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    splashColor: accentGold.withOpacity(0.1),
                                    onTap: () => isNetworkingVisible.value = !isNetworkingVisible.value,
                                    child: Padding(
                                      padding: const EdgeInsets.all(20),
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [accentGold.withOpacity(0.2), accentGold.withOpacity(0.1)],
                                              ),
                                              borderRadius: BorderRadius.circular(14),
                                            ),
                                            child: Icon(Icons.visibility, color: accentGold, size: 24),
                                          ),
                                          SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Networking Visibility',
                                                  style: GoogleFonts.inter(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                    color: navyBlue,
                                                  ),
                                                ),
                                                SizedBox(height: 4),
                                                Text(
                                                  isNetworkingVisible.value ? 'Visible to others' : 'Hidden from networking',
                                                  style: GoogleFonts.inter(
                                                    fontSize: 13,
                                                    color: textDark.withOpacity(0.6),
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Transform.scale(
                                            scale: 1.0 + pulse * 0.03,
                                            child: Switch(
                                              value: isNetworkingVisible.value,
                                              onChanged: (val) async {
                                                isNetworkingVisible.value = val;
                                                // ✅ Save to preferences
                                                final prefs = await SharedPreferences.getInstance();
                                                await prefs.setBool('networking_visible', val);
                                                
                                                // ✅ Show feedback
                                                if (context.mounted) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: Row(
                                                        children: [
                                                          Icon(
                                                            val ? Icons.visibility : Icons.visibility_off,
                                                            color: Colors.white,
                                                          ),
                                                          const SizedBox(width: 12),
                                                          Text(
                                                            val 
                                                              ? 'Your profile is now visible to others' 
                                                              : 'Your profile is now hidden',
                                                            style: GoogleFonts.inter(),
                                                          ),
                                                        ],
                                                      ),
                                                      backgroundColor: val ? primaryGreen : Colors.grey,
                                                      duration: Duration(seconds: 2),
                                                    ),
                                                  );
                                                }
                                              },
                                              activeColor: accentGold,
                                              activeTrackColor: accentGold.withOpacity(0.5),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  
                  // Session Reminders Toggle Card
                  AnimatedBuilder(
                    animation: Listenable.merge([carouselCtrl, pulseCtrl]),
                    builder: (_, __) {
                      final cv = carouselCtrl.value;
                      final pulse = pulseCtrl.value;
                      final parallaxOffset = math.sin((0.6) + (cv * math.pi)) * 2;
                      
                      return MouseRegion(
                        onEnter: (_) => hoveredIdx.value = 1,
                        onExit: (_) => hoveredIdx.value = null,
                        child: Transform.translate(
                          offset: Offset(parallaxOffset, 0),
                          child: Transform.scale(
                            scale: hoveredIdx.value == 1 ? 1.01 : 1.0,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 20),
                              decoration: BoxDecoration(
                                color: lightGrey,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(color: Colors.white.withOpacity(0.9), blurRadius: hoveredIdx.value == 1 ? 18 : 15, offset: Offset(-6, -6)),
                                  BoxShadow(color: Colors.black.withOpacity(hoveredIdx.value == 1 ? 0.12 : 0.1), blurRadius: hoveredIdx.value == 1 ? 18 : 15, offset: Offset(6, 6)),
                                  BoxShadow(color: primaryGreen.withOpacity(0.15 + pulse * 0.1), blurRadius: 25),
                                ],
                              ),
                              child: Container(
                                margin: EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: pureWhite,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    splashColor: primaryGreen.withOpacity(0.1),
                                    onTap: () => sessionReminders.value = !sessionReminders.value,
                                    child: Padding(
                                      padding: const EdgeInsets.all(20),
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [primaryGreen.withOpacity(0.2), primaryGreen.withOpacity(0.1)],
                                              ),
                                              borderRadius: BorderRadius.circular(14),
                                            ),
                                            child: Icon(Icons.notifications_active, color: primaryGreen, size: 24),
                                          ),
                                          SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Session Reminders',
                                                  style: GoogleFonts.inter(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                    color: navyBlue,
                                                  ),
                                                ),
                                                SizedBox(height: 4),
                                                Text(
                                                  sessionReminders.value ? 'Push notifications enabled' : 'Notifications disabled',
                                                  style: GoogleFonts.inter(
                                                    fontSize: 13,
                                                    color: textDark.withOpacity(0.6),
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Transform.scale(
                                            scale: 1.0 + pulse * 0.03,
                                            child: Switch(
                                              value: sessionReminders.value,
                                              onChanged: (val) async {
                                                sessionReminders.value = val;
                                                // ✅ Save to preferences
                                                final prefs = await SharedPreferences.getInstance();
                                                await prefs.setBool('session_reminders', val);
                                                
                                                // ✅ Show feedback
                                                if (context.mounted) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: Row(
                                                        children: [
                                                          Icon(
                                                            val ? Icons.notifications_active : Icons.notifications_off,
                                                            color: Colors.white,
                                                          ),
                                                          const SizedBox(width: 12),
                                                          Text(
                                                            val 
                                                              ? 'Session reminders enabled' 
                                                              : 'Session reminders disabled',
                                                            style: GoogleFonts.inter(),
                                                          ),
                                                        ],
                                                      ),
                                                      backgroundColor: val ? primaryGreen : Colors.grey,
                                                      duration: Duration(seconds: 2),
                                                    ),
                                                  );
                                                }
                                              },
                                              activeColor: primaryGreen,
                                              activeTrackColor: primaryGreen.withOpacity(0.5),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  
                  // Logout Button
                  AnimatedBuilder(
                    animation: Listenable.merge([carouselCtrl, pulseCtrl]),
                    builder: (_, __) {
                      final cv = carouselCtrl.value;
                      final pulse = pulseCtrl.value;
                      final parallaxOffset = math.sin((0.9) + (cv * math.pi)) * 2;
                      
                      return MouseRegion(
                        onEnter: (_) => hoveredIdx.value = 2,
                        onExit: (_) => hoveredIdx.value = null,
                        child: Transform.translate(
                          offset: Offset(parallaxOffset, 0),
                          child: Transform.scale(
                            scale: hoveredIdx.value == 2 ? 1.02 : 1.0,
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () async {
                                  // Logout logic here
                                  await TokenManager.clearToken();
                                  
                                  if (!context.mounted) return;
                                  
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Logged out successfully!', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                                      backgroundColor: Colors.green,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  );
                                  
                                  // Navigate to login screen after a short delay
                                  Future.delayed(const Duration(milliseconds: 500), () {
                                    if (context.mounted) {
                                      Navigator.pushNamedAndRemoveUntil(
                                        context,
                                        '/login',
                                        (route) => false, // Remove all previous routes
                                      );
                                    }
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 18),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [Colors.red[600]!, Colors.red[700]!],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(color: Colors.red.withOpacity(0.3 + pulse * 0.2), blurRadius: 20, offset: Offset(0, 8)),
                                      if (hoveredIdx.value == 2) BoxShadow(color: Colors.red.withOpacity(0.5), blurRadius: 30, spreadRadius: 2),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.logout, color: pureWhite, size: 24),
                                      SizedBox(width: 12),
                                      Text(
                                        'Logout',
                                        style: GoogleFonts.inter(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                          color: pureWhite,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
        ],
      ),
      ),
      bottomNavigationBar: FixedBottomNav(currentIndex: 3),
    );
  }
  
  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: const Color(0xFF2D2D2D).withOpacity(0.6),
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1F3A),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Wormhole Background Painter for Profile
class _ProfileWormholePainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color accentColor;

  _ProfileWormholePainter(this.progress, this.primaryColor, this.accentColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final center = Offset(size.width * 0.5, size.height * 0.3);
    
    // Draw profile aura rings
    for (int i = 0; i < 6; i++) {
      final radius = 40 + i * 20 + math.sin(progress * math.pi + i) * 10;
      
      paint.color = Color.lerp(primaryColor, accentColor, (i / 6))!.withOpacity(0.15 - i * 0.02);
      canvas.drawCircle(center, radius, paint);
    }
    
    // Draw connecting lines
    for (int i = 0; i < 4; i++) {
      final angle = (i / 4) * 2 * math.pi + progress * math.pi;
      final startRadius = 50;
      final endRadius = 120;
      
      final x1 = center.dx + math.cos(angle) * startRadius;
      final y1 = center.dy + math.sin(angle) * startRadius;
      final x2 = center.dx + math.cos(angle) * endRadius;
      final y2 = center.dy + math.sin(angle) * endRadius;
      
      paint.color = accentColor.withOpacity(0.1);
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
    }
  }

  @override
  bool shouldRepaint(_ProfileWormholePainter oldDelegate) => true;
}

// Progress Ring Painter
class _ProgressRingPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color accentColor;
  final double strokeWidth;

  _ProgressRingPainter({
    required this.progress,
    required this.primaryColor,
    required this.accentColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    
    // Background circle
    final bgPaint = Paint()
      ..color = primaryColor.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    
    canvas.drawCircle(center, radius, bgPaint);
    
    // Progress arc with gradient
    final rect = Rect.fromCircle(center: center, radius: radius);
    final gradient = SweepGradient(
      colors: [primaryColor, accentColor, primaryColor],
      stops: [0.0, 0.5, 1.0],
    );
    
    final progressPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_ProgressRingPainter oldDelegate) => 
      progress != oldDelegate.progress;
}
