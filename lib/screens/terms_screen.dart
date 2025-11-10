import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import 'dart:math' as math;
import 'login_screen_qr_only.dart';

class TermsScreen extends StatefulWidget {
  @override
  _TermsScreenState createState() => _TermsScreenState();
}

class _TermsScreenState extends State<TermsScreen> with TickerProviderStateMixin {
  bool _agreedToTerms = false;
  late AnimationController _backgroundController;
  late AnimationController _slideController;
  late AnimationController _pulseController;
  
  // Digital Nigeria Colors
  static const Color primaryGreen = Color(0xFF00A651);
  static const Color darkGreen = Color(0xFF006837);
  static const Color accentGold = Color(0xFFFDB913);
  static const Color navyBlue = Color(0xFF1A1F3A);
  static const Color lightGrey = Color(0xFFF5F5F5);
  static const Color pureWhite = Color(0xFFFFFFFF);

  @override
  void initState() {
    super.initState();
    _backgroundController = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    )..repeat(reverse: true);
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    _slideController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _acceptTerms() async {
    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.warning, color: Colors.white),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Please accept the terms and conditions to continue',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('agreed_to_terms', true);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreenQROnly()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGrey,
      body: Stack(
        children: [
          // Animated background pattern
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _backgroundController,
              builder: (context, child) {
                return CustomPaint(
                  painter: TermsBackgroundPainter(
                    animationValue: _backgroundController.value,
                  ),
                );
              },
            ),
          ),
          
          // Main content
          SafeArea(
            child: Column(
              children: [
                // Header
                _buildHeader(),
                
                // Content
                Expanded(
                  child: _buildContent(),
                ),
                
                // Bottom action bar
                _buildBottomBar(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return AnimatedBuilder(
      animation: Listenable.merge([_slideController, _pulseController]),
      builder: (context, child) {
        final slideValue = Curves.easeOut.transform(_slideController.value);
        final pulseValue = _pulseController.value;
        
        return Transform.translate(
          offset: Offset(0, -50 * (1 - slideValue)),
          child: Opacity(
            opacity: slideValue,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    primaryGreen,
                    darkGreen,
                    Color.lerp(darkGreen, navyBlue, 0.5)!,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: primaryGreen.withOpacity(0.3 + pulseValue * 0.2),
                    blurRadius: 20 + pulseValue * 10,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Logo and title row
                    Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: primaryGreen,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: accentGold.withOpacity(0.5 + pulseValue * 0.3),
                                blurRadius: 15 + pulseValue * 5,
                                spreadRadius: 3,
                              ),
                            ],
                            border: Border.all(
                              color: accentGold,
                              width: 3,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Image.asset(
                              'images/digitalnigeria.png',
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(Icons.event, color: pureWhite, size: 28);
                              },
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'DIGITAL NIGERIA INTERNATIONAL',
                                style: GoogleFonts.inter(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  color: pureWhite,
                                  letterSpacing: 1.5,
                                  height: 1.1,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Conference 2025',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: accentGold,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    // Title
                    Text(
                      'Terms & Conditions',
                      style: GoogleFonts.inter(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: pureWhite,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Please read carefully before proceeding',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: pureWhite.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent() {
    return AnimatedBuilder(
      animation: _slideController,
      builder: (context, child) {
        final slideValue = Curves.easeOut.transform(_slideController.value);
        
        return Transform.translate(
          offset: Offset(0, 30 * (1 - slideValue)),
          child: Opacity(
            opacity: slideValue,
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: pureWhite,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSection(
                        icon: Icons.event,
                        title: 'Welcome',
                        content:
                            'Welcome to the Digital Nigeria 2025 Conference App! This application is designed to enhance your conference experience by providing access to schedules, speaker information, networking opportunities, and real-time updates.',
                      ),
                      SizedBox(height: 24),
                      _buildSection(
                        icon: Icons.privacy_tip,
                        title: 'Data Privacy',
                        content:
                            'Your privacy is important to us. We collect and process your personal information (name, email, organization) solely for event management purposes. Your data will not be shared with third parties without your explicit consent.',
                      ),
                      SizedBox(height: 24),
                      _buildSection(
                        icon: Icons.qr_code_scanner,
                        title: 'QR Code Authentication',
                        content:
                            'You will use your unique QR code for secure authentication and networking. Please do not share your QR code with others as it contains your personal attendee information.',
                      ),
                      SizedBox(height: 24),
                      _buildSection(
                        icon: Icons.photo_camera,
                        title: 'Media & Photography',
                        content:
                            'By attending this event, you consent to be photographed and filmed. Media captured may be used for promotional purposes on our website, social media, and marketing materials.',
                      ),
                      SizedBox(height: 24),
                      _buildSection(
                        icon: Icons.security,
                        title: 'Code of Conduct',
                        content:
                            'All attendees are expected to behave professionally and respectfully. Harassment, discrimination, or disruptive behavior will not be tolerated and may result in removal from the event.',
                      ),
                      SizedBox(height: 24),
                      _buildSection(
                        icon: Icons.devices,
                        title: 'App Usage',
                        content:
                            'This app requires an active internet connection for full functionality. We recommend connecting to the venue Wi-Fi for the best experience. Push notifications will keep you informed of important updates.',
                      ),
                      SizedBox(height: 24),
                      _buildSection(
                        icon: Icons.update,
                        title: 'Updates & Changes',
                        content:
                            'Event schedules, speaker lineups, and venue information are subject to change. We will notify you of any significant updates through the app.',
                      ),
                      SizedBox(height: 24),
                      _buildSection(
                        icon: Icons.gavel,
                        title: 'Liability',
                        content:
                            'The event organizers are not responsible for personal belongings, injuries, or any losses incurred during the conference. Attendees participate at their own risk.',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSection({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                primaryGreen.withOpacity(0.15),
                primaryGreen.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: primaryGreen,
            size: 24,
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: navyBlue,
                ),
              ),
              SizedBox(height: 8),
              Text(
                content,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: navyBlue.withOpacity(0.7),
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return AnimatedBuilder(
      animation: Listenable.merge([_slideController, _pulseController]),
      builder: (context, child) {
        final slideValue = Curves.easeOut.transform(_slideController.value);
        final pulseValue = _pulseController.value;
        
        return Transform.translate(
          offset: Offset(0, 50 * (1 - slideValue)),
          child: Opacity(
            opacity: slideValue,
            child: Container(
              decoration: BoxDecoration(
                color: pureWhite,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: Offset(0, -10),
                  ),
                ],
              ),
              padding: EdgeInsets.fromLTRB(24, 20, 24, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Checkbox
                  InkWell(
                    onTap: () {
                      setState(() {
                        _agreedToTerms = !_agreedToTerms;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: lightGrey,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _agreedToTerms ? primaryGreen : Colors.grey.shade300,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration: Duration(milliseconds: 200),
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: _agreedToTerms ? primaryGreen : pureWhite,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: _agreedToTerms ? primaryGreen : Colors.grey.shade400,
                                width: 2,
                              ),
                            ),
                            child: _agreedToTerms
                                ? Icon(
                                    Icons.check,
                                    color: pureWhite,
                                    size: 16,
                                  )
                                : null,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'I have read and agree to the Terms & Conditions',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: navyBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  // Continue button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _acceptTerms,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _agreedToTerms ? primaryGreen : Colors.grey.shade400,
                        foregroundColor: pureWhite,
                        elevation: _agreedToTerms ? 8 : 2,
                        shadowColor: _agreedToTerms 
                            ? primaryGreen.withOpacity(0.5 + pulseValue * 0.3)
                            : Colors.black12,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Continue to App',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, size: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// Custom painter for animated background
class TermsBackgroundPainter extends CustomPainter {
  final double animationValue;
  
  TermsBackgroundPainter({required this.animationValue});
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;
    
    // Draw animated circles
    for (int i = 0; i < 5; i++) {
      final progress = (animationValue + i * 0.2) % 1.0;
      final radius = size.width * 0.3 * progress;
      final opacity = (1 - progress) * 0.03;
      
      paint.color = Color(0xFF00A651).withOpacity(opacity);
      
      canvas.drawCircle(
        Offset(
          size.width * (0.2 + i * 0.15),
          size.height * (0.3 + math.sin(progress * math.pi) * 0.2),
        ),
        radius,
        paint,
      );
    }
  }
  
  @override
  bool shouldRepaint(TermsBackgroundPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
