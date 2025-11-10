import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'dart:math';
import 'dart:ui';

/// 🎨 DIGITAL NIGERIA 2025 - MASTERPIECE LOGIN SCREEN
/// The pinnacle of luxury, culture, and innovation
/// Combining: Royal aesthetics + Afro-futurism + Cyber tech + Apple polish

class LoginScreenMasterpiece extends StatefulWidget {
  const LoginScreenMasterpiece({super.key});

  @override
  State<LoginScreenMasterpiece> createState() => _LoginScreenMasterpieceState();
}

class _LoginScreenMasterpieceState extends State<LoginScreenMasterpiece>
    with TickerProviderStateMixin {
  // Animation Controllers - Orchestrating the visual symphony
  late AnimationController _particleController;
  late AnimationController _waveController;
  late AnimationController _glowController;
  late AnimationController _patternController;
  late AnimationController _breatheController;
  late AnimationController _shimmerController;

  // Form Controllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _organizationController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();

  // State Management
  bool _isLoginMode = true;
  bool _showTokenModal = false;
  bool _showScannerEffect = false;
  String _selectedTier = 'Delegate';

  // 🎨 DESIGN SYSTEM - Premium Color Palette
  static const Color royalBlue = Color(0xFF1E3A8A);
  static const Color deepNavy = Color(0xFF0F172A);
  static const Color luxuryGold = Color(0xFFFFD700);
  static const Color emeraldGreen = Color(0xFF10B981);
  static const Color neonTeal = Color(0xFF06B6D4);
  static const Color silverBlue = Color(0xFF60A5FA);
  static const Color softWhite = Color(0xFFFAFAFA);
  static const Color deepPurple = Color(0xFF6366F1);

  // 💎 TIER SYSTEM - VIP to Visitor
  final Map<String, Map<String, dynamic>> _tiers = {
    'VIP': {
      'price': '₦500,000',
      'badge': 'EXECUTIVE',
      'gradient': const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFD700), Color(0xFFFFA500), Color(0xFFFF8C00)],
      ),
      'glowColor': const Color(0xFFFFD700),
      'icon': Icons.workspace_premium,
      'features': [
        'Exclusive VIP Lounge Access',
        'Private Networking Sessions',
        'Premium Front-Row Seating',
        'Luxury Dining Experience',
        '1-on-1 Speaker Meetings',
        'VIP Gift Package',
      ],
    },
    'Delegate': {
      'price': '₦150,000',
      'badge': 'PROFESSIONAL',
      'gradient': const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF60A5FA), Color(0xFF3B82F6), Color(0xFF2563EB)],
      ),
      'glowColor': const Color(0xFF3B82F6),
      'icon': Icons.business_center,
      'features': [
        'Full Conference Access',
        'All Workshop Sessions',
        'Networking Events',
        'Digital Resource Library',
        'Certificate of Attendance',
      ],
    },
    'Visitor': {
      'price': '₦10,000',
      'badge': 'EXPLORER',
      'gradient': const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF10B981), Color(0xFF059669), Color(0xFF047857)],
      ),
      'glowColor': const Color(0xFF10B981),
      'icon': Icons.badge,
      'features': [
        'Exhibition Hall Access',
        'General Sessions',
        'Networking Lounge',
        'Event Materials',
      ],
    },
  };

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _particleController = AnimationController(
      duration: const Duration(seconds: 25),
      vsync: this,
    )..repeat();

    _waveController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();

    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _patternController = AnimationController(
      duration: const Duration(seconds: 15),
      vsync: this,
    )..repeat();

    _breatheController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat(reverse: true);

    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _particleController.dispose();
    _waveController.dispose();
    _glowController.dispose();
    _patternController.dispose();
    _breatheController.dispose();
    _shimmerController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _organizationController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  // 📸 QR Scanner with animated effect
  Future<void> _scanQRBadge() async {
    setState(() => _showScannerEffect = true);
    await Future.delayed(const Duration(milliseconds: 600));

    try {
      String scanResult = await FlutterBarcodeScanner.scanBarcode(
        '#FFD700',
        'Cancel',
        true,
        ScanMode.QR,
      );

      setState(() => _showScannerEffect = false);

      if (scanResult != '-1' && mounted) {
        _showPremiumNotification(
          '✓ Badge Verified',
          'Welcome to Digital Nigeria 2025',
          isSuccess: true,
        );
      }
    } catch (e) {
      setState(() => _showScannerEffect = false);
      if (mounted) {
        _showPremiumNotification(
          'Scanner Unavailable',
          'Please use manual login',
          isSuccess: false,
        );
      }
    }
  }

  void _handleAuthentication() {
    if (_isLoginMode) {
      if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
        _showPremiumNotification(
          'Authentication Required',
          'Please enter your credentials',
          isSuccess: false,
        );
        return;
      }
      _showPremiumNotification(
        'Welcome Back',
        'Entering Digital Nigeria 2025',
        isSuccess: true,
      );
    } else {
      if (_nameController.text.isEmpty ||
          _emailController.text.isEmpty ||
          _phoneController.text.isEmpty) {
        _showPremiumNotification(
          'Complete Registration',
          'All fields are required',
          isSuccess: false,
        );
        return;
      }
      _handlePayment();
    }
  }

  void _handlePayment() {
    final tier = _tiers[_selectedTier]!;
    _showPremiumNotification(
      'Processing Payment',
      '${tier['price']} via Paystack',
      isSuccess: true,
    );
  }

  void _showPremiumNotification(String title, String message,
      {required bool isSuccess}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.error_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    message,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor:
            isSuccess ? emeraldGreen : const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(20),
        elevation: 12,
        duration: const Duration(milliseconds: 3000),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: deepNavy,
      body: Stack(
        children: [
          // 🌌 Layer 1: Animated Background - Data particles & waves
          _buildAnimatedBackground(),

          // 🎨 Layer 2: Adire Pattern Overlay
          _buildCulturalPatternOverlay(),

          // 📱 Layer 3: Main Content
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  children: [
                    SizedBox(height: screenHeight * 0.06),

                    // 🇳🇬 Event Banner - Pride of Nigeria
                    _buildEventBanner(),

                    SizedBox(height: screenHeight * 0.04),

                    // 🔍 QR Scanner - Instant Access
                    _buildPremiumQRScanner(),

                    SizedBox(height: screenHeight * 0.04),

                    // 💎 Glass Panel - Login/Register Form
                    _buildGlassmorphismForm(),

                    if (!_isLoginMode) ...[
                      SizedBox(height: screenHeight * 0.04),
                      _buildTierSelectionCards(),
                    ],

                    SizedBox(height: screenHeight * 0.04),

                    // ⚡ Primary Action Button
                    _buildPremiumActionButton(),

                    const SizedBox(height: 20),

                    // 🔑 Token Access & Mode Toggle
                    _buildFooterActions(),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),

          // 🎭 Overlays
          if (_showScannerEffect) _buildScannerOverlay(),
          if (_showTokenModal) _buildTokenAccessModal(),
        ],
      ),
    );
  }

  // 🌌 BACKGROUND: Particle system representing data flow
  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: Listenable.merge([_particleController, _waveController]),
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                deepNavy,
                royalBlue.withOpacity(0.4),
                deepPurple.withOpacity(0.3),
                deepNavy,
              ],
              stops: const [0.0, 0.3, 0.6, 1.0],
            ),
          ),
          child: CustomPaint(
            painter: DataParticlePainter(
              particleProgress: _particleController.value,
              waveProgress: _waveController.value,
            ),
            child: Container(),
          ),
        );
      },
    );
  }

  // 🎨 CULTURAL LAYER: Subtle Adire-inspired patterns
  Widget _buildCulturalPatternOverlay() {
    return AnimatedBuilder(
      animation: _patternController,
      builder: (context, child) {
        return Positioned.fill(
          child: CustomPaint(
            painter: AdireCulturalPainter(
              progress: _patternController.value,
              opacity: 0.08,
            ),
          ),
        );
      },
    );
  }

  // 🇳🇬 EVENT BANNER: Pride and Innovation
  Widget _buildEventBanner() {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                luxuryGold.withOpacity(0.15),
                emeraldGreen.withOpacity(0.1),
                royalBlue.withOpacity(0.15),
              ],
            ),
            border: Border.all(
              color: luxuryGold.withOpacity(0.3 + _shimmerController.value * 0.2),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: luxuryGold.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.stars, color: luxuryGold, size: 24),
                  const SizedBox(width: 12),
                  Flexible(
                    child: ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: [luxuryGold, emeraldGreen, neonTeal],
                      ).createShader(bounds),
                      child: Text(
                        'DIGITAL NIGERIA 2025',
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(Icons.stars, color: luxuryGold, size: 24),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Innovating Africa\'s Future',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: softWhite.withOpacity(0.9),
                  letterSpacing: 2,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }

  // 🔍 QR SCANNER: Premium animated scanner
  Widget _buildPremiumQRScanner() {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return GestureDetector(
          onTap: _scanQRBadge,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 28),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [
                  neonTeal.withOpacity(0.2),
                  silverBlue.withOpacity(0.15),
                ],
              ),
              border: Border.all(
                color: Color.lerp(
                  neonTeal,
                  silverBlue,
                  _glowController.value,
                )!,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: neonTeal.withOpacity(_glowController.value * 0.4),
                  blurRadius: 20 + _glowController.value * 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.qr_code_scanner_rounded,
                  color: neonTeal,
                  size: 28,
                ),
                const SizedBox(width: 14),
                Text(
                  'SCAN BADGE FOR INSTANT ACCESS',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: softWhite,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 💎 GLASSMORPHISM FORM: Apple-level polish
  Widget _buildGlassmorphismForm() {
    return AnimatedBuilder(
      animation: _breatheController,
      builder: (context, child) {
        return Transform.scale(
          scale: 1.0 + (_breatheController.value * 0.01),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: royalBlue.withOpacity(0.3),
                  blurRadius: 30,
                  spreadRadius: 5,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 40,
                  offset: const Offset(0, 20),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.2),
                        Colors.white.withOpacity(0.1),
                        Colors.white.withOpacity(0.05),
                      ],
                    ),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.25),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: [luxuryGold, silverBlue, emeraldGreen],
                        ).createShader(bounds),
                        child: Text(
                          _isLoginMode ? 'WELCOME BACK' : 'JOIN THE FUTURE',
                          style: GoogleFonts.poppins(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isLoginMode
                            ? 'Sign in to continue your journey'
                            : 'Create your Digital Nigeria account',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: softWhite.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Form Fields
                      if (!_isLoginMode) ...[
                        _buildPremiumTextField(
                          controller: _nameController,
                          label: 'Full Name',
                          icon: Icons.person_outline_rounded,
                        ),
                        const SizedBox(height: 20),
                      ],

                      _buildPremiumTextField(
                        controller: _emailController,
                        label: 'Email Address',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),

                      const SizedBox(height: 20),

                      if (!_isLoginMode) ...[
                        _buildPremiumTextField(
                          controller: _phoneController,
                          label: 'Phone Number',
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 20),
                        _buildPremiumTextField(
                          controller: _organizationController,
                          label: 'Organization (Optional)',
                          icon: Icons.business_outlined,
                        ),
                      ],

                      if (_isLoginMode) ...[
                        _buildPremiumTextField(
                          controller: _passwordController,
                          label: 'Password',
                          icon: Icons.lock_outline_rounded,
                          obscureText: true,
                        ),
                      ],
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

  // 📝 PREMIUM TEXT FIELD: Minimalist luxury
  Widget _buildPremiumTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: luxuryGold,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.15),
                Colors.white.withOpacity(0.08),
              ],
            ),
            border: Border.all(
              color: Colors.white.withOpacity(0.25),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: royalBlue.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            style: GoogleFonts.inter(
              color: softWhite,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: silverBlue, size: 22),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
              hintText: label,
              hintStyle: GoogleFonts.inter(
                color: Colors.white38,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // 🎯 TIER CARDS: Luxury selection experience
  Widget _buildTierSelectionCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [luxuryGold, silverBlue, emeraldGreen],
          ).createShader(bounds),
          child: Text(
            'SELECT YOUR EXPERIENCE',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Choose the tier that matches your journey',
          style: GoogleFonts.inter(
            fontSize: 13,
            color: softWhite.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: 24),
        ..._tiers.entries.map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildLuxuryTierCard(entry.key, entry.value),
          ),
        ),
      ],
    );
  }

  // 💎 LUXURY TIER CARD: Premium selection
  Widget _buildLuxuryTierCard(String tier, Map<String, dynamic> details) {
    final isSelected = _selectedTier == tier;

    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return GestureDetector(
          onTap: () => setState(() => _selectedTier = tier),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            transform: Matrix4.identity()
              ..translate(0.0, isSelected ? -4.0 : 0.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: (details['glowColor'] as Color).withOpacity(
                    isSelected ? 0.4 + _glowController.value * 0.2 : 0.15,
                  ),
                  blurRadius: isSelected ? 25 : 15,
                  spreadRadius: isSelected ? 3 : 0,
                  offset: Offset(0, isSelected ? 8 : 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: isSelected
                        ? details['gradient']
                        : LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.12),
                              Colors.white.withOpacity(0.06),
                            ],
                          ),
                    border: Border.all(
                      color: isSelected
                          ? (details['glowColor'] as Color).withOpacity(0.6)
                          : Colors.white.withOpacity(0.2),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          // Icon Badge
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: isSelected
                                  ? Colors.white.withOpacity(0.25)
                                  : (details['glowColor'] as Color)
                                      .withOpacity(0.2),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: (details['glowColor'] as Color)
                                            .withOpacity(0.4),
                                        blurRadius: 15,
                                        spreadRadius: 2,
                                      ),
                                    ]
                                  : [],
                            ),
                            child: Icon(
                              details['icon'],
                              color: isSelected
                                  ? Colors.white
                                  : details['glowColor'],
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 16),

                          // Tier Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tier.toUpperCase(),
                                  style: GoogleFonts.poppins(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    details['badge'],
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Price
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                details['price'],
                                style: GoogleFonts.poppins(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              if (isSelected)
                                Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.5),
                                        blurRadius: 10,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.check_rounded,
                                    color: details['glowColor'],
                                    size: 18,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Features List
                      ...List.generate(
                        (details['features'] as List).length,
                        (index) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: isSelected
                                    ? Colors.white.withOpacity(0.9)
                                    : (details['glowColor'] as Color)
                                        .withOpacity(0.7),
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  details['features'][index],
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withOpacity(0.95),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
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

  // ⚡ PREMIUM ACTION BUTTON: Gradient masterpiece
  Widget _buildPremiumActionButton() {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          height: 62,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              colors: _isLoginMode
                  ? [royalBlue, deepPurple, silverBlue]
                  : [luxuryGold, const Color(0xFFFFA500), emeraldGreen],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [
              BoxShadow(
                color: (_isLoginMode ? royalBlue : luxuryGold)
                    .withOpacity(0.5),
                blurRadius: 30,
                spreadRadius: 2,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _handleAuthentication,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _isLoginMode
                      ? 'ENTER DIGITAL NIGERIA'
                      : 'PROCEED TO PAYMENT',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: _isLoginMode ? Colors.white : deepNavy,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  _isLoginMode
                      ? Icons.arrow_forward_rounded
                      : Icons.payment_rounded,
                  color: _isLoginMode ? Colors.white : deepNavy,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 🔑 FOOTER ACTIONS: Token + Mode Toggle
  Widget _buildFooterActions() {
    return Column(
      children: [
        // Token Access
        TextButton.icon(
          onPressed: () => setState(() => _showTokenModal = true),
          icon: Icon(Icons.vpn_key_rounded, color: neonTeal, size: 20),
          label: Text(
            'HAVE AN ACCESS TOKEN?',
            style: GoogleFonts.inter(
              color: neonTeal,
              fontWeight: FontWeight.w700,
              fontSize: 13,
              letterSpacing: 1,
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Mode Toggle
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _isLoginMode
                  ? 'New to Digital Nigeria?'
                  : 'Already have an account?',
              style: GoogleFonts.inter(
                color: softWhite.withOpacity(0.6),
                fontSize: 14,
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _isLoginMode = !_isLoginMode),
              child: Text(
                _isLoginMode ? 'Create Account' : 'Sign In',
                style: GoogleFonts.inter(
                  color: luxuryGold,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // 🎭 SCANNER OVERLAY: Futuristic scanning effect
  Widget _buildScannerOverlay() {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            color: Colors.black.withOpacity(0.85),
            child: Center(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Color.lerp(
                      neonTeal,
                      luxuryGold,
                      _glowController.value,
                    )!,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: neonTeal.withOpacity(_glowController.value * 0.6),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        painter: ScannerGridPainter(
                          progress: _glowController.value,
                        ),
                        size: const Size(280, 280),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.qr_code_scanner_rounded,
                            color: neonTeal,
                            size: 80,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'SCANNING BADGE',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: neonTeal,
                              letterSpacing: 2,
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
    );
  }

  // 🔑 TOKEN MODAL: Premium access
  Widget _buildTokenAccessModal() {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
      child: Container(
        color: Colors.black.withOpacity(0.9),
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(32),
            padding: const EdgeInsets.all(36),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  luxuryGold.withOpacity(0.3),
                  royalBlue.withOpacity(0.2),
                  emeraldGreen.withOpacity(0.2),
                ],
              ),
              border: Border.all(
                color: luxuryGold.withOpacity(0.5),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: luxuryGold.withOpacity(0.3),
                  blurRadius: 40,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [luxuryGold, emeraldGreen],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: luxuryGold.withOpacity(0.5),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.vpn_key_rounded,
                    color: deepNavy,
                    size: 45,
                  ),
                ),
                const SizedBox(height: 24),
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [luxuryGold, emeraldGreen],
                  ).createShader(bounds),
                  child: Text(
                    'ACCESS TOKEN',
                    style: GoogleFonts.poppins(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Enter your unique access code',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: softWhite.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 28),
                TextField(
                  controller: _tokenController,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3,
                  ),
                  decoration: InputDecoration(
                    hintText: 'XXXX-XXXX-XXXX',
                    hintStyle: GoogleFonts.poppins(
                      color: Colors.white30,
                      letterSpacing: 3,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: luxuryGold),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: luxuryGold.withOpacity(0.5),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: luxuryGold, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => setState(() => _showTokenModal = false),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          'CANCEL',
                          style: GoogleFonts.inter(
                            color: softWhite.withOpacity(0.7),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() => _showTokenModal = false);
                          _showPremiumNotification(
                            'Token Validated',
                            'Access granted successfully',
                            isSuccess: true,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: luxuryGold,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'VALIDATE',
                          style: GoogleFonts.poppins(
                            color: deepNavy,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// 🌌 DATA PARTICLE PAINTER: Connectivity visualization
class DataParticlePainter extends CustomPainter {
  final double particleProgress;
  final double waveProgress;

  DataParticlePainter({
    required this.particleProgress,
    required this.waveProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Floating data particles
    for (int i = 0; i < 60; i++) {
      final x = (size.width * (i % 10) / 10) +
          sin(particleProgress * 2 * pi + i) * 25;
      final y = (size.height * (i / 60)) +
          cos(particleProgress * pi + i) * 30;

      paint.color = Color.lerp(
        const Color(0xFF60A5FA),
        const Color(0xFFFFD700),
        (i % 4) / 4,
      )!
          .withOpacity(0.2 + sin(particleProgress * pi + i) * 0.2);

      canvas.drawCircle(
        Offset(x % size.width, y % size.height),
        1.5 + cos(particleProgress * pi + i),
        paint,
      );
    }

    // Wave lines representing data flow
    final wavePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF10B981).withOpacity(0.2);

    for (int i = 0; i < 4; i++) {
      final path = Path();
      final yOffset = size.height * (i / 4);

      for (double x = 0; x < size.width; x += 10) {
        final y = yOffset +
            sin((x / size.width * 2 * pi) +
                    (waveProgress * 2 * pi) +
                    (i * pi / 2)) *
                20;
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, wavePaint);
    }
  }

  @override
  bool shouldRepaint(DataParticlePainter oldDelegate) => true;
}

// 🎨 ADIRE CULTURAL PAINTER: Nigerian heritage patterns
class AdireCulturalPainter extends CustomPainter {
  final double progress;
  final double opacity;

  AdireCulturalPainter({
    required this.progress,
    required this.opacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFD700).withOpacity(opacity)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Zigzag Adire pattern
    for (int row = 0; row < 12; row++) {
      final y = size.height * (row / 12);
      final offset = sin(progress * 2 * pi + row) * 15;

      final path = Path();
      for (double x = 0; x < size.width; x += 40) {
        if (x == 0) {
          path.moveTo(x, y + offset);
        } else {
          path.lineTo(x, y + offset + (x % 80 == 0 ? 20 : -20));
        }
      }
      canvas.drawPath(path, paint);
    }

    // Diamond motifs
    paint.style = PaintingStyle.fill;
    paint.color = const Color(0xFF10B981).withOpacity(opacity * 0.6);

    for (int i = 0; i < 8; i++) {
      final x = size.width * ((i % 4) / 4) + 40;
      final y = size.height * ((i / 8)) +
          sin(progress * 2 * pi + i) * 30;

      final path = Path()
        ..moveTo(x, y - 8)
        ..lineTo(x + 8, y)
        ..lineTo(x, y + 8)
        ..lineTo(x - 8, y)
        ..close();

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(AdireCulturalPainter oldDelegate) => true;
}

// 🔍 SCANNER GRID PAINTER: Futuristic hologram grid
class ScannerGridPainter extends CustomPainter {
  final double progress;

  ScannerGridPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFF06B6D4).withOpacity(0.3)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Vertical lines
    for (double x = 0; x < size.width; x += 20) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        gridPaint,
      );
    }

    // Horizontal lines
    for (double y = 0; y < size.height; y += 20) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    // Scanning line
    final scanPaint = Paint()
      ..color = const Color(0xFFFFD700).withOpacity(0.8)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(0, size.height * progress),
      Offset(size.width, size.height * progress),
      scanPaint,
    );
  }

  @override
  bool shouldRepaint(ScannerGridPainter oldDelegate) => true;
}
