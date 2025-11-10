import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:animate_do/animate_do.dart';
import 'package:simple_animations/simple_animations.dart';
import 'package:sprung/sprung.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'register_screen_brand.dart';
import 'scan_qr_screen.dart';
import '../services/api_service.dart';
import '../config/api_config.dart';  // ✅ Add for debugging API URLs
import '../utils/token_manager.dart';
import '../utils/responsive.dart';
import '../widgets/video_background.dart';
import 'home_screen.dart';

/// Digital Nigeria 2025 - Brand-Aligned Login Screen
/// 
/// Features:
/// - Official Digital Nigeria brand colors from digitalnigeria.gov.ng
/// - Clean, modern, professional design
/// - QR badge quick login
/// - Token-based registration flow
/// - Multi-tier registration (VIP, Delegate, Visitor)
/// - Paystack payment integration
/// 
/// Color Palette (from Digital Nigeria website):
/// - Primary Green: #00A651 (Nigerian green - primary brand color)
/// - Dark Green: #006837 (deeper shade for depth)
/// - Gold/Amber: #FDB913 (accent color from Nigerian flag theme)
/// - Navy Blue: #1A1F3A (professional dark tone)
/// - White: #FFFFFF (clean backgrounds)
/// - Light Grey: #F5F5F5 (input fields, subtle backgrounds)

class LoginScreenBrand extends HookWidget {
  const LoginScreenBrand({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Form keys and controllers using hooks
    final formKey = useMemoized(() => GlobalKey<FormState>());
    final emailController = useTextEditingController();
    final passwordController = useTextEditingController();
    
    // State hooks
    final rememberMe = useState(false);
    final obscurePassword = useState(true);
    final isLoading = useState(false);
    final mousePosition = useState(Offset.zero);
    
    // Ultra animation controllers with physics
    final heroController = useAnimationController(
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);
    
    final breathingController = useAnimationController(
      duration: const Duration(milliseconds: 4000),
    )..repeat(reverse: true);
    
    final particleController = useAnimationController(
      duration: const Duration(milliseconds: 6000),
    )..repeat();
    
    final glowController = useAnimationController(
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    
    // ✅ Load saved email on startup (Remember Me functionality)
    useEffect(() {
      Future<void> loadSavedEmail() async {
        final savedEmail = await TokenManager.getEmail();
        if (savedEmail != null && savedEmail.isNotEmpty) {
          emailController.text = savedEmail;
          rememberMe.value = true;
        }
      }
      loadSavedEmail();
      return null;
    }, []);
    
    // Mouse tracking for parallax
    useEffect(() {
      void onMouseMove(PointerEvent event) {
        mousePosition.value = event.localPosition;
      }
      return null;
    }, []);
    
    // Digital Nigeria Brand Colors
    const Color primaryGreen = Color(0xFF00A651);
    const Color darkGreen = Color(0xFF006837);
    const Color accentGold = Color(0xFFFDB913);
    const Color navyBlue = Color(0xFF1A1F3A);
    const Color lightGrey = Color(0xFFF5F5F5);
    const Color darkGrey = Color(0xFF666666);
    const Color pureWhite = Color(0xFFFFFFFF);
    const Color textDark = Color(0xFF2D2D2D);

    Future<void> handleLogin() async {
      if (formKey.currentState!.validate()) {
        isLoading.value = true;
        
        try {
          print("🔐 Attempting login with email: ${emailController.text.trim()}");
          print("📡 API Base URL: ${ApiConfig.apiBaseUrl}");
          print("📡 Login Endpoint: ${ApiConfig.apiBaseUrl}${ApiConfig.login}");
          
          // Real API call
          final result = await ApiService().login(
            email: emailController.text.trim(),
            password: passwordController.text,
            rememberMe: rememberMe.value,
          );
          
          print("📦 Login API Response: $result");
          
          isLoading.value = false;
          
          if (result['success']) {
            print("✅ Login successful!");
            
            // Save token and user ID
            final token = result['data']['token'];
            final userId = result['data']['user']['id'].toString();
            await TokenManager.saveToken(token, userId);
            
            // ✅ Save full user data (including qr_code, full_name, tier, etc.)
            await TokenManager.saveUserData(result['data']['user']);
            
            // Save user data if needed
            if (rememberMe.value) {
              await TokenManager.saveEmail(emailController.text.trim());
            }
            
            // Show success message
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.white),
                      const SizedBox(width: 12),
                      Text(
                        'Welcome to Digital Nigeria 2025!',
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  backgroundColor: primaryGreen,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              );
              
              // Navigate to home screen
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => HomeScreen()),
              );
            }
          } else {
            // Show error message
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.white),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          result['message'] ?? 'Login failed. Please try again.',
                          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  duration: const Duration(seconds: 4),
                ),
              );
            }
          }
        } catch (e) {
          print("❌ Login Error: $e");
          print("❌ Error Type: ${e.runtimeType}");
          print("❌ Error Details: ${e.toString()}");
          
          isLoading.value = false;
          
          // Determine error message based on error type
          String errorMessage = 'Network error. Please check your connection.';
          
          if (e.toString().contains('SocketException') || 
              e.toString().contains('Failed to fetch') ||
              e.toString().contains('ClientException')) {
            errorMessage = 'Cannot connect to server. Please check:\n• Your internet connection\n• Server is running\n• API URL is correct';
          } else if (e.toString().contains('TimeoutException')) {
            errorMessage = 'Connection timeout. Server is taking too long to respond.';
          } else if (e.toString().contains('FormatException')) {
            errorMessage = 'Server returned invalid data. Please contact support.';
          }
          
          // Show error message
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        errorMessage,
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                  ],
                ),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
          }
        }
      }
    }

    void handleQRScan() {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ScanQRScreen()),
      );
    }

    void handleForgotPassword() {
      final resetEmailController = TextEditingController();  // ✅ Moved outside dialog
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Reset Password',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w700,
              color: navyBlue,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Enter your email address and we\'ll send you a reset link.',
                style: GoogleFonts.inter(color: darkGrey),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: resetEmailController,  // ✅ Now using the correct controller
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email',
                  prefixIcon: const Icon(Icons.email_outlined, color: primaryGreen),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: primaryGreen, width: 2),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.inter(color: darkGrey),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final email = resetEmailController.text.trim();
                
                // ✅ Validate email before sending
                if (email.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Please enter your email address',
                        style: GoogleFonts.inter(),
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                
                if (!email.contains('@')) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Please enter a valid email address',
                        style: GoogleFonts.inter(),
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                
                Navigator.pop(context);
                
                // Show loading indicator
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text('Sending reset link...', style: GoogleFonts.inter()),
                      ],
                    ),
                    duration: Duration(seconds: 10),
                  ),
                );
                
                // ✅ Real API call for password reset
                try {
                  print("📧 Sending password reset to: $email");  // ✅ Debug log
                  
                  final result = await ApiService().forgotPassword(
                    email: email,
                  );
                  
                  print("📬 Password reset response: $result");  // ✅ Debug log
                  
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            Icon(
                              result['success'] ? Icons.check_circle : Icons.error,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                result['success']
                                    ? 'Password reset link sent to $email. Please check your inbox and spam folder.'
                                    : result['message'] ?? 'Failed to send reset link. Please try again.',
                                style: GoogleFonts.inter(),
                              ),
                            ),
                          ],
                        ),
                        backgroundColor: result['success'] ? primaryGreen : Colors.red,
                        duration: Duration(seconds: 4),
                      ),
                    );
                  }
                } catch (e) {
                  print("❌ Password reset error: $e");  // ✅ Debug log
                  
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            Icon(Icons.error, color: Colors.white),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Network error: Unable to send reset link. Please check your internet connection and try again.',
                                style: GoogleFonts.inter(),
                              ),
                            ),
                          ],
                        ),
                        backgroundColor: Colors.red,
                        duration: Duration(seconds: 5),
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Send Link',
                style: GoogleFonts.inter(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }

    // 🔥 ULTRA REVOLUTIONARY HERO SECTION WITH FLUTTER_HOOKS 🔥
    Widget buildUltraHeroSection() {
      return AnimatedBuilder(
        animation: Listenable.merge([heroController, breathingController, glowController]),
        builder: (context, child) {
          final heroValue = heroController.value;
          final breathValue = breathingController.value;
          final glowValue = glowController.value;
          
          return Container(
            width: double.infinity,
            height: 280,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  primaryGreen,
                  Color.lerp(primaryGreen, darkGreen, heroValue)!,
                  darkGreen,
                ],
                stops: [0.0, heroValue, 1.0],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
              boxShadow: [
                BoxShadow(
                  color: primaryGreen.withOpacity(0.4 + glowValue * 0.3),
                  blurRadius: 30 + glowValue * 20,
                  spreadRadius: 5 + glowValue * 5,
                  offset: Offset(0, 10 + glowValue * 5),
                ),
                BoxShadow(
                  color: primaryGreen.withOpacity(0.2 * glowValue),
                  blurRadius: 50,
                  spreadRadius: 10,
                  offset: const Offset(0, 0),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Video Background - MORE PRONOUNCED WITH DARKER GREEN OVERLAY
                const VideoBackground(
                  videoPath: 'assets/videos/shutterstock.mp4',
                  opacity: 0.6, // INCREASED from 0.2 to 0.6
                ),
                
                // Dark green overlay to make video more obvious
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          darkGreen.withOpacity(0.4),
                          primaryGreen.withOpacity(0.3),
                          darkGreen.withOpacity(0.5),
                        ],
                      ),
                    ),
                  ),
                ),
                
                // 🎨 DYNAMIC PATTERN OVERLAY
                Positioned.fill(
                  child: CustomPaint(
                    painter: DynamicNigerianPatternPainter(
                      animationValue: heroValue,
                      breathValue: breathValue,
                    ),
                  ),
                ),
                
                // 💫 MAIN CONTENT - FADE IN FROM RIGHT TO LEFT
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // 🚀 DIGITAL NIGERIA LOGO - Fade in from Right
                      Transform.scale(
                        scale: 1.0 + (breathValue * 0.08),
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: primaryGreen,  // ✅ Changed to green background
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: primaryGreen.withOpacity(0.5 + glowValue * 0.3),
                                blurRadius: 20 + glowValue * 10,
                                spreadRadius: 3 + glowValue * 3,
                              ),
                              BoxShadow(
                                color: primaryGreen.withOpacity(0.25),
                                blurRadius: 35,
                                spreadRadius: 8,
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Image.asset(
                              'images/digital_nigeria_logo.png',
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [primaryGreen, pureWhite, primaryGreen],
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.event,
                                    color: navyBlue,
                                    size: 45,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 1200.ms, delay: 300.ms)
                          .slideX(begin: 1.5, end: 0, duration: 1200.ms, curve: Curves.easeOutCubic),
                      
                      const SizedBox(height: 20),
                      
                      // 🎯 DIGITAL NIGERIA TITLE - Fade in from Right
                      Text(
                        'DIGITAL NIGERIA',
                        style: GoogleFonts.inter(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: pureWhite,
                          letterSpacing: 3.0,
                          shadows: [
                            Shadow(
                              color: primaryGreen.withOpacity(0.8),
                              blurRadius: 20,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 1000.ms, delay: 600.ms)
                          .slideX(begin: 1.2, end: 0, duration: 1000.ms, curve: Curves.easeOutCubic),
                      
                      const SizedBox(height: 8),
                      
                      // 💎 SUBTITLE - Fade in from Right
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              primaryGreen.withOpacity(0.25),
                              primaryGreen.withOpacity(0.15),
                              primaryGreen.withOpacity(0.25),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: primaryGreen.withOpacity(0.4),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: primaryGreen.withOpacity(0.3),
                              blurRadius: 15,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Text(
                          'International Conference 2025',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: pureWhite,
                            letterSpacing: 1.5,
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 900.ms, delay: 900.ms)
                          .slideX(begin: 0.8, end: 0, duration: 900.ms, curve: Curves.easeOutCubic),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    // 🌍 RETURN THE REVOLUTIONARY ULTRA-ANIMATED UI
    // Responsive padding and sizing
    final horizontalPadding = context.responsivePadding;
    final maxWidth = context.maxContentWidth;
    
    return Scaffold(
      backgroundColor: pureWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // 🔥 ULTRA REVOLUTIONARY HERO SECTION
              buildUltraHeroSection(),
              
              // 💫 ULTRA ANIMATED CONTENT
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Column(
                  children: AnimationConfiguration.toStaggeredList(
                    duration: const Duration(milliseconds: 400),
                    childAnimationBuilder: (widget) => SlideAnimation(
                      verticalOffset: 30.0,
                      curve: Sprung.overDamped,
                      child: FadeInAnimation(
                        curve: Curves.easeOutCubic,
                        child: widget,
                      ),
                    ),
                    children: [
                      SizedBox(height: context.responsive(mobile: 32, tablet: 40, desktop: 48)),
                      
                      // Welcome Title with ULTRA animations
                      buildWelcomeTitle(glowController),
                      
                      SizedBox(height: context.responsive(mobile: 32, tablet: 40, desktop: 48)),
                      
                      // Login Form with physics animations
                      buildLoginForm(formKey, emailController, passwordController, obscurePassword, primaryGreen, darkGrey, textDark, lightGrey),
                      
                      const SizedBox(height: 20),
                      
                      // QR Quick Login with ripple
                      buildQRQuickLogin(handleQRScan, primaryGreen, darkGreen, navyBlue, darkGrey, pureWhite, accentGold, particleController),
                      
                      const SizedBox(height: 24),
                      
                      // Remember & Forgot with micro-interactions
                      buildRememberAndForgot(rememberMe, handleForgotPassword, primaryGreen, textDark, darkGrey, accentGold, glowController),
                      
                      const SizedBox(height: 32),
                      
                      // Login Button with EXTREME animations
                      buildLoginButton(isLoading, handleLogin, primaryGreen, pureWhite, accentGold, breathingController),
                      
                      const SizedBox(height: 24),
                      
                      // Footer with stagger
                      buildFooterLinks(context, primaryGreen, navyBlue, darkGrey, pureWhite, accentGold),
                      
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom painter for subtle Nigerian pattern background
class _NigerianPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Draw subtle geometric pattern
    const spacing = 30.0;
    for (double i = 0; i < size.width; i += spacing) {
      for (double j = 0; j < size.height; j += spacing) {
        canvas.drawCircle(Offset(i, j), 3, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 🔥 ULTRA DYNAMIC PATTERN PAINTER WITH ANIMATIONS
class DynamicNigerianPatternPainter extends CustomPainter {
  final double animationValue;
  final double breathValue;

  DynamicNigerianPatternPainter({
    required this.animationValue,
    required this.breathValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Animated gradient paint
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withOpacity(0.1),
          const Color(0xFFFDB913).withOpacity(0.2 * breathValue),
          Colors.white.withOpacity(0.1),
        ],
        stops: [0.0, animationValue, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Dynamic geometric pattern
    final spacing = 35.0 + (breathValue * 5);
    for (double i = 0; i < size.width; i += spacing) {
      for (double j = 0; j < size.height; j += spacing) {
        final offset = Offset(
          i + math.sin((animationValue * math.pi * 2) + (j / 50)) * 5,
          j + math.cos((animationValue * math.pi * 2) + (i / 50)) * 5,
        );
        canvas.drawCircle(offset, 2 + (breathValue * 2), paint);
      }
    }

    // Animated lines
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.1 + breathValue * 0.1)
      ..strokeWidth = 1.5;

    for (int i = 0; i < 5; i++) {
      final y = (size.height / 5) * i + (animationValue * 20);
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(DynamicNigerianPatternPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.breathValue != breathValue;
  }
}

// 🚀 ULTRA ANIMATED HELPER WIDGETS

Widget buildWelcomeTitle(AnimationController glowController) {
  return AnimatedBuilder(
    animation: glowController,
    builder: (context, child) {
      return Column(
        children: [
          // 🌊 WAVY TEXT WITH COLOR TRANSITION (Black → Green) - CENTERED WITH EQUAL SPACING
          Center(
            child: SizedBox(
              width: 320, // Adjusted for closer spacing
              height: 60,
              child: Stack(
                alignment: Alignment.center,
                children: List.generate(13, (index) { // 'Welcome Back!' = 13 chars
                  final text = 'Welcome Back!';
                  // Calculate wave offset for each character
                  final wavePhase = (glowController.value * 2 * math.pi) - (index * 0.3);
                  final yOffset = math.sin(wavePhase) * 8;
                  
                  // Color interpolation based on wave position
                  final colorProgress = (math.sin(wavePhase) + 1) / 2; // 0 to 1
                  final textColor = Color.lerp(
                    Colors.black,
                    const Color(0xFF00A651), // primaryGreen
                    colorProgress,
                  )!;
                  
                  // EQUAL SPACING - closer together
                  final characterSpacing = 23.0; // Reduced from 26.5 for tighter spacing
                  
                  return Positioned(
                    left: 20 + (index * characterSpacing), // Equal spacing between all characters
                    top: 15 + yOffset,
                    child: Text(
                      text[index],
                      style: GoogleFonts.inter(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: textColor,
                        letterSpacing: 0, // No additional letter spacing
                        shadows: [
                          Shadow(
                            color: const Color(0xFF00A651).withOpacity(0.3 * colorProgress),
                            blurRadius: 15,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Sign in to access your Digital Nigeria experience',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 15,
              color: const Color(0xFF666666),
              height: 1.6,
            ),
          )
              .animate()
              .fadeIn(delay: 200.ms, duration: 800.ms)
              .slideY(begin: 0.3, end: 0, curve: Curves.easeOutCubic),
        ],
      );
    },
  );
}

Widget buildLoginForm(
  GlobalKey<FormState> formKey,
  TextEditingController emailController,
  TextEditingController passwordController,
  ValueNotifier<bool> obscurePassword,
  Color primaryGreen,
  Color darkGrey,
  Color textDark,
  Color lightGrey,
) {
  return Form(
    key: formKey,
    child: Column(
      children: [
        // Email Field with ULTRA animations
        TextFormField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          style: GoogleFonts.inter(
            fontSize: 15,
            color: textDark,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            labelText: 'Email',
            hintText: 'Enter your email address',
            prefixIcon: Icon(Icons.email_outlined, color: primaryGreen, size: 22),
            labelStyle: GoogleFonts.inter(
              color: darkGrey,
              fontWeight: FontWeight.w600,
            ),
            filled: true,
            fillColor: lightGrey,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: primaryGreen, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Please enter your email';
            if (!value.contains('@')) return 'Please enter a valid email';
            return null;
          },
        )
            .animate()
            .fadeIn(delay: 300.ms, duration: 600.ms, curve: Curves.easeOut)
            .slideX(begin: -0.2, end: 0, curve: Sprung.overDamped)
            .shimmer(delay: 1000.ms, duration: 2000.ms, color: const Color(0xFFFDB913).withOpacity(0.1)),
        
        const SizedBox(height: 20),
        
        // Password Field
        ValueListenableBuilder<bool>(
          valueListenable: obscurePassword,
          builder: (context, isObscure, child) {
            return TextFormField(
              controller: passwordController,
              obscureText: isObscure,
              style: GoogleFonts.inter(
                fontSize: 15,
                color: textDark,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                labelText: 'Password',
                hintText: 'Enter your password',
                prefixIcon: Icon(Icons.lock_outline, color: primaryGreen, size: 22),
                suffixIcon: IconButton(
                  icon: Icon(
                    isObscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    color: darkGrey,
                  ),
                  onPressed: () {
                    obscurePassword.value = !isObscure;
                  },
                ),
                labelStyle: GoogleFonts.inter(
                  color: darkGrey,
                  fontWeight: FontWeight.w600,
                ),
                filled: true,
                fillColor: lightGrey,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: primaryGreen, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'Please enter your password';
                if (value.length < 6) return 'Password must be at least 6 characters';
                return null;
              },
            )
                .animate()
                .fadeIn(delay: 400.ms, duration: 600.ms, curve: Curves.easeOut)
                .slideX(begin: 0.2, end: 0, curve: Sprung.overDamped)
                .shimmer(delay: 1200.ms, duration: 2000.ms, color: const Color(0xFFFDB913).withOpacity(0.1));
          },
        ),
      ],
    ),
  );
}

Widget buildQRQuickLogin(
  VoidCallback onTap,
  Color primaryGreen,
  Color darkGreen,
  Color navyBlue,
  Color darkGrey,
  Color pureWhite,
  Color accentGold,
  AnimationController particleController,
) {
  return AnimatedBuilder(
    animation: particleController,
    builder: (context, child) {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              primaryGreen.withOpacity(0.15 + particleController.value * 0.05),
              darkGreen.withOpacity(0.08),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: primaryGreen.withOpacity(0.4 + particleController.value * 0.2),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryGreen.withOpacity(0.2 + particleController.value * 0.1),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            splashColor: primaryGreen.withOpacity(0.3),
            highlightColor: primaryGreen.withOpacity(0.2),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryGreen, darkGreen],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: primaryGreen.withOpacity(0.4),
                          blurRadius: 12,
                          spreadRadius: 2,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.qr_code_scanner,
                      color: Colors.white,
                      size: 30,
                    ),
                  )
                      .animate(onPlay: (controller) => controller.repeat())
                      .rotate(begin: 0, end: 0.05, duration: 1000.ms)
                      .then()
                      .rotate(begin: 0.05, end: 0, duration: 1000.ms),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quick Login with Badge',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: navyBlue,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Scan your QR badge for instant access',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: darkGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: primaryGreen,
                    size: 20,
                  )
                      .animate(onPlay: (controller) => controller.repeat())
                      .slideX(begin: 0, end: 0.2, duration: 800.ms)
                      .then()
                      .slideX(begin: 0.2, end: 0, duration: 800.ms),
                ],
              ),
            ),
          ),
        ),
      )
          .animate()
          .fadeIn(delay: 600.ms, duration: 800.ms)
          .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.0, 1.0), curve: Sprung.overDamped)
          .shimmer(delay: 1500.ms, duration: 2500.ms, color: accentGold.withOpacity(0.3));
    },
  );
}

Widget buildRememberAndForgot(
  ValueNotifier<bool> rememberMe,
  VoidCallback onForgotPassword,
  Color primaryGreen,
  Color textDark,
  Color darkGrey,
  Color accentGold,
  AnimationController glowController,
) {
  return AnimatedBuilder(
    animation: glowController,
    builder: (context, child) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ValueListenableBuilder<bool>(
            valueListenable: rememberMe,
            builder: (context, value, child) {
              return Row(
                children: [
                  SizedBox(
                    width: 26,
                    height: 26,
                    child: Checkbox(
                      value: value,
                      onChanged: (newValue) async {
                        rememberMe.value = newValue ?? false;
                        // ✅ Clear saved email if unchecked
                        if (!(newValue ?? false)) {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.remove('user_email');
                        }
                      },
                      activeColor: primaryGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  )
                      .animate()
                      .scale(delay: 700.ms, duration: 400.ms, curve: Sprung.overDamped),
                  const SizedBox(width: 10),
                  Text(
                    'Remember me',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: textDark,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 750.ms, duration: 400.ms),
                ],
              );
            },
          ),
          TextButton(
            onPressed: onForgotPassword,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            child: Text(
              'Forgot Password?',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: primaryGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
          )
              .animate(onPlay: (controller) => controller.repeat())
              .shimmer(duration: 3000.ms, color: accentGold.withOpacity(0.3 + glowController.value * 0.2)),
        ],
      );
    },
  );
}

Widget buildLoginButton(
  ValueNotifier<bool> isLoading,
  VoidCallback onPressed,
  Color primaryGreen,
  Color pureWhite,
  Color accentGold,
  AnimationController breathingController,
) {
  return ValueListenableBuilder<bool>(
    valueListenable: isLoading,
    builder: (context, loading, child) {
      return AnimatedBuilder(
        animation: breathingController,
        builder: (context, child) {
          return Transform.scale(
            scale: 1.0 + (breathingController.value * 0.02),
            child: SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton(
                onPressed: loading ? null : onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  foregroundColor: pureWhite,
                  elevation: 8 + breathingController.value * 4,
                  shadowColor: primaryGreen.withOpacity(0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: loading
                    ? Shimmer.fromColors(
                        baseColor: pureWhite,
                        highlightColor: accentGold,
                        child: const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                          ),
                        ),
                      )
                    : Text(
                        'LOGIN',
                        style: GoogleFonts.inter(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
              ),
            ),
          )
              .animate(onPlay: (controller) => controller.repeat())
              .shimmer(delay: 2000.ms, duration: 2000.ms, color: accentGold.withOpacity(0.4))
              .then()
              .shake(hz: 0.5, curve: Curves.easeInOut);
        },
      );
    },
  );
}

Widget buildFooterLinks(
  BuildContext context,
  Color primaryGreen,
  Color navyBlue,
  Color darkGrey,
  Color pureWhite,
  Color accentGold,
) {
  return Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Don't have an account? ",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: darkGrey,
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RegisterScreenBrand(),
                ),
              );
            },
            child: Text(
              'Sign Up',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: primaryGreen,
                fontWeight: FontWeight.w800,
              ),
            ),
          )
              .animate(onPlay: (controller) => controller.repeat())
              .shimmer(duration: 2500.ms, color: accentGold.withOpacity(0.3)),
        ],
      )
          .animate()
          .fadeIn(delay: 1000.ms, duration: 600.ms)
          .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
    ],
  );
}
