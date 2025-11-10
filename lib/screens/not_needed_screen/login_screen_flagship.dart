import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'dart:math';
import 'dart:ui';

/// 🏆 DIGITAL NIGERIA 2025 - FLAGSHIP MASTERPIECE
/// Museum-level design: Where Apple meets Afro-futurism in Lagos Tech City
/// Five visual philosophies unified: Luxury × Tech × Culture × Minimal × Cinematic

class LoginScreenFlagship extends StatefulWidget {
  const LoginScreenFlagship({super.key});

  @override
  State<LoginScreenFlagship> createState() => _LoginScreenFlagshipState();
}

class _LoginScreenFlagshipState extends State<LoginScreenFlagship>
    with TickerProviderStateMixin {
  // 🎭 Animation Orchestra - 8 synchronized controllers
  late AnimationController _particleController;
  late AnimationController _circuitController;
  late AnimationController _glowPulseController;
  late AnimationController _scanLineController;
  late AnimationController _shimmerController;
  late AnimationController _depthController;
  late AnimationController _floatController;
  late AnimationController _rippleController;

  // Form state
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _organizationController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();

  bool _isLoginMode = true;
  bool _showTokenModal = false;
  bool _showScannerHologram = false;
  String _selectedTier = 'Delegate';
  bool _emailFocused = false;
  bool _passwordFocused = false;

  // 🎨 FLAGSHIP COLOR SYSTEM - Museum-level palette
  static const Color midnight = Color(0xFF0A0A0F); // Deep cosmic black
  static const Color royalNavy = Color(0xFF1A1F3A); // Premium navy
  static const Color royalBlue = Color(0xFF1E40AF); // Prestige blue
  static const Color imperialGold = Color(0xFFFFB800); // Premium gold
  static const Color platinumGold = Color(0xFFFFF4D6); // Light gold
  static const Color emeraldPride = Color(0xFF059669); // Nigerian green
  static const Color sapphireBlue = Color(0xFF0EA5E9); // Tech blue
  static const Color neonCyan = Color(0xFF06D6A0); // Futuristic cyan
  static const Color ivoryWhite = Color(0xFFFAFAFA); // Pure white
  static const Color champagneGold = Color(0xFFD4AF37); // Vintage gold
  static const Color bronzeMetal = Color(0xFFCD7F32); // Bronze accent

  // 💎 TIER SYSTEM - Presidential to Explorer
  final Map<String, Map<String, dynamic>> _tiers = {
    'VIP': {
      'name': 'PRESIDENTIAL',
      'price': '₦500,000',
      'subtitle': 'Elite Executive Access',
      'gradient': const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFD700), // Gold
          Color(0xFFFFB800), // Imperial
          Color(0xFFF59E0B), // Amber
        ],
        stops: [0.0, 0.5, 1.0],
      ),
      'glowColor': Color(0xFFFFD700),
      'accentColor': Color(0xFFFFF4D6),
      'icon': Icons.military_tech_rounded,
      'badge': '👑',
      'features': [
        'Presidential Lounge Access',
        'VIP Concierge Service',
        'Front-Row Premium Seating',
        'Exclusive Networking Suite',
        '1-on-1 Speaker Sessions',
        'Luxury Dining Experience',
        'Commemorative Gift Package',
        'Priority Event Updates',
      ],
    },
    'Delegate': {
      'name': 'PROFESSIONAL',
      'price': '₦150,000',
      'subtitle': 'Full Conference Experience',
      'gradient': const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF0EA5E9), // Sapphire
          Color(0xFF1E40AF), // Royal Blue
          Color(0xFF3730A3), // Indigo
        ],
        stops: [0.0, 0.5, 1.0],
      ),
      'glowColor': Color(0xFF0EA5E9),
      'accentColor': Color(0xFF93C5FD),
      'icon': Icons.business_center_rounded,
      'badge': '⭐',
      'features': [
        'Complete Conference Access',
        'All Workshop Sessions',
        'Networking Events',
        'Speaker Q&A Sessions',
        'Digital Resource Library',
        'Certificate of Attendance',
        'Lunch & Refreshments',
      ],
    },
    'Visitor': {
      'name': 'EXPLORER',
      'price': '₦10,000',
      'subtitle': 'Exhibition & General Access',
      'gradient': const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF059669), // Emerald
          Color(0xFF047857), // Green
          Color(0xFF065F46), // Dark Green
        ],
        stops: [0.0, 0.5, 1.0],
      ),
      'glowColor': Color(0xFF059669),
      'accentColor': Color(0xFF6EE7B7),
      'icon': Icons.explore_rounded,
      'badge': '🌟',
      'features': [
        'Exhibition Hall Access',
        'General Sessions',
        'Innovation Showcase',
        'Networking Lounge',
        'Event Materials',
      ],
    },
  };

  @override
  void initState() {
    super.initState();
    _initializeAnimationOrchestra();
  }

  void _initializeAnimationOrchestra() {
    _particleController = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    )..repeat();

    _circuitController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    _glowPulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _scanLineController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    )..repeat();

    _depthController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat(reverse: true);

    _floatController = AnimationController(
      duration: const Duration(milliseconds: 4000),
      vsync: this,
    )..repeat(reverse: true);

    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _particleController.dispose();
    _circuitController.dispose();
    _glowPulseController.dispose();
    _scanLineController.dispose();
    _shimmerController.dispose();
    _depthController.dispose();
    _floatController.dispose();
    _rippleController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _organizationController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  // 📸 QR Holographic Scanner
  Future<void> _activateHolographicScanner() async {
    setState(() => _showScannerHologram = true);
    await Future.delayed(const Duration(milliseconds: 700));

    try {
      String scanResult = await FlutterBarcodeScanner.scanBarcode(
        '#FFB800',
        'Close Scanner',
        true,
        ScanMode.QR,
      );

      setState(() => _showScannerHologram = false);

      if (scanResult != '-1' && mounted) {
        _showPrestigeNotification(
          '✓ Badge Authenticated',
          'Welcome to Digital Nigeria 2025',
          isSuccess: true,
        );
      }
    } catch (e) {
      setState(() => _showScannerHologram = false);
      if (mounted) {
        _showPrestigeNotification(
          'Scanner Inactive',
          'Please use credential login',
          isSuccess: false,
        );
      }
    }
  }

  void _handleAuthentication() {
    if (_isLoginMode) {
      if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
        _showPrestigeNotification(
          'Credentials Required',
          'Please complete all fields',
          isSuccess: false,
        );
        return;
      }
      _showPrestigeNotification(
        'Welcome Back',
        'Accessing Digital Nigeria 2025',
        isSuccess: true,
      );
    } else {
      if (_nameController.text.isEmpty ||
          _emailController.text.isEmpty ||
          _phoneController.text.isEmpty) {
        _showPrestigeNotification(
          'Registration Incomplete',
          'All fields required to continue',
          isSuccess: false,
        );
        return;
      }
      _processPaymentFlow();
    }
  }

  void _processPaymentFlow() {
    final tier = _tiers[_selectedTier]!;
    _showPrestigeNotification(
      'Payment Processing',
      '${tier['price']} via Paystack Secure',
      isSuccess: true,
    );
  }

  void _showPrestigeNotification(String title, String message,
      {required bool isSuccess}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.2),
              ),
              child: Icon(
                isSuccess
                    ? Icons.check_circle_rounded
                    : Icons.error_outline_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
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
                  const SizedBox(height: 2),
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
        backgroundColor: isSuccess ? emeraldPride : const Color(0xFFDC2626),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: const EdgeInsets.all(20),
        elevation: 20,
        duration: const Duration(milliseconds: 3500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: midnight,
      body: Stack(
        children: [
          // 🌌 Layer 1: Cosmic Particle Background
          _buildCosmicParticleField(),

          // ⚡ Layer 2: Circuit Pattern Overlay
          _buildAfroTechCircuitry(),

          // 🎨 Layer 3: Main Content with Parallax
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  children: [
                    SizedBox(height: screenHeight * 0.05),

                    // 🇳🇬 Presidential Event Header
                    _buildPresidentialHeader(),

                    SizedBox(height: screenHeight * 0.04),

                    // 🔮 Holographic QR Scanner
                    _buildHolographicQRScanner(),

                    SizedBox(height: screenHeight * 0.04),

                    // 💎 Platinum Glass Authentication Panel
                    _buildPlatinumGlassPanel(),

                    if (!_isLoginMode) ...[
                      SizedBox(height: screenHeight * 0.05),
                      _buildPrestigeTierSystem(),
                    ],

                    SizedBox(height: screenHeight * 0.04),

                    // ⚡ Prestige Action Button
                    _buildPrestigeActionButton(),

                    const SizedBox(height: 24),

                    // 🔑 Footer Navigation
                    _buildFooterNavigation(),

                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          ),

          // 🎭 Floating Overlays
          if (_showScannerHologram) _buildHologramScannerOverlay(),
          if (_showTokenModal) _buildTokenVaultModal(),
        ],
      ),
    );
  }

  // 🌌 COSMIC PARTICLE FIELD - Futuristic background
  Widget _buildCosmicParticleField() {
    return AnimatedBuilder(
      animation: Listenable.merge([_particleController, _floatController]),
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topLeft,
              radius: 1.5,
              colors: [
                royalNavy,
                midnight,
                const Color(0xFF0F0F1E),
                midnight,
              ],
              stops: const [0.0, 0.4, 0.7, 1.0],
            ),
          ),
          child: CustomPaint(
            painter: CosmicParticlePainter(
              particleProgress: _particleController.value,
              floatIntensity: _floatController.value,
            ),
            child: Container(),
          ),
        );
      },
    );
  }

  // ⚡ AFRO-TECH CIRCUITRY - Cultural geometric patterns
  Widget _buildAfroTechCircuitry() {
    return AnimatedBuilder(
      animation: _circuitController,
      builder: (context, child) {
        return Positioned.fill(
          child: CustomPaint(
            painter: AfroTechCircuitPainter(
              progress: _circuitController.value,
              opacity: 0.12,
            ),
          ),
        );
      },
    );
  }

  // 🇳🇬 PRESIDENTIAL HEADER - Event banner with prestige
  Widget _buildPresidentialHeader() {
    return AnimatedBuilder(
      animation: Listenable.merge([_shimmerController, _glowPulseController]),
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                imperialGold.withOpacity(0.15),
                sapphireBlue.withOpacity(0.1),
                emeraldPride.withOpacity(0.12),
              ],
            ),
            border: Border.all(
              width: 2,
              color: Color.lerp(
                imperialGold,
                neonCyan,
                _shimmerController.value,
              )!
                  .withOpacity(0.4 + _glowPulseController.value * 0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: imperialGold.withOpacity(
                  0.15 + _glowPulseController.value * 0.15,
                ),
                blurRadius: 30,
                spreadRadius: 5,
              ),
              BoxShadow(
                color: sapphireBlue.withOpacity(0.1),
                blurRadius: 40,
                spreadRadius: 8,
              ),
            ],
          ),
          child: Column(
            children: [
              // Presidential Badge
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [imperialGold, champagneGold],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: imperialGold.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '🇳🇬',
                    style: const TextStyle(fontSize: 30),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Main Title
              ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: [
                    imperialGold,
                    platinumGold,
                    sapphireBlue,
                    neonCyan,
                  ],
                  stops: const [0.0, 0.3, 0.7, 1.0],
                ).createShader(bounds),
                child: Text(
                  'DIGITAL NIGERIA 2025',
                  style: GoogleFonts.poppins(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 3,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 12),

              // Subtitle
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  color: Colors.white.withOpacity(0.1),
                  border: Border.all(
                    color: imperialGold.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  'Powering Africa\'s Innovation Renaissance',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: platinumGold,
                    letterSpacing: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 🔮 HOLOGRAPHIC QR SCANNER
  Widget _buildHolographicQRScanner() {
    return AnimatedBuilder(
      animation: Listenable.merge([_glowPulseController, _rippleController]),
      builder: (context, child) {
        return GestureDetector(
          onTap: _activateHolographicScanner,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 32),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                colors: [
                  neonCyan.withOpacity(0.25),
                  sapphireBlue.withOpacity(0.15),
                ],
              ),
              border: Border.all(
                width: 2,
                color: Color.lerp(
                  neonCyan,
                  sapphireBlue,
                  _glowPulseController.value,
                )!
                    .withOpacity(0.6),
              ),
              boxShadow: [
                BoxShadow(
                  color: neonCyan.withOpacity(
                    0.3 + _glowPulseController.value * 0.3,
                  ),
                  blurRadius: 25 + _glowPulseController.value * 15,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: neonCyan.withOpacity(0.2),
                    border: Border.all(
                      color: neonCyan.withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.qr_code_scanner_rounded,
                    color: neonCyan,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HOLOGRAPHIC SCANNER',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: ivoryWhite,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Scan badge for instant access',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: ivoryWhite.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 💎 PLATINUM GLASS PANEL - Authentication form
  Widget _buildPlatinumGlassPanel() {
    return AnimatedBuilder(
      animation: _depthController,
      builder: (context, child) {
        return Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(sin(_depthController.value * pi) * 0.015),
          alignment: Alignment.center,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: royalBlue.withOpacity(0.3),
                  blurRadius: 40,
                  spreadRadius: 8,
                  offset: Offset(0, 12 + _depthController.value * 8),
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.6),
                  blurRadius: 50,
                  offset: Offset(0, 20 + _depthController.value * 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                child: Container(
                  padding: const EdgeInsets.all(36),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.18),
                        Colors.white.withOpacity(0.12),
                        Colors.white.withOpacity(0.08),
                      ],
                    ),
                    border: Border.all(
                      width: 1.5,
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Form Header
                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [imperialGold, sapphireBlue],
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ShaderMask(
                                  shaderCallback: (bounds) => LinearGradient(
                                    colors: [
                                      imperialGold,
                                      platinumGold,
                                      sapphireBlue,
                                    ],
                                  ).createShader(bounds),
                                  child: Text(
                                    _isLoginMode
                                        ? 'WELCOME BACK'
                                        : 'JOIN THE RENAISSANCE',
                                    style: GoogleFonts.poppins(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _isLoginMode
                                      ? 'Access your digital future'
                                      : 'Register for exclusive access',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: ivoryWhite.withOpacity(0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 36),

                      // Form Fields
                      if (!_isLoginMode) ...[
                        _buildPlatinumTextField(
                          controller: _nameController,
                          label: 'Full Name',
                          icon: Icons.person_outline_rounded,
                          hint: 'Enter your full name',
                        ),
                        const SizedBox(height: 24),
                      ],

                      _buildPlatinumTextField(
                        controller: _emailController,
                        label: 'Email Address',
                        icon: Icons.email_outlined,
                        hint: 'your.email@example.com',
                        keyboardType: TextInputType.emailAddress,
                        isFocused: _emailFocused,
                        onFocusChange: (focused) =>
                            setState(() => _emailFocused = focused),
                      ),

                      const SizedBox(height: 24),

                      if (!_isLoginMode) ...[
                        _buildPlatinumTextField(
                          controller: _phoneController,
                          label: 'Phone Number',
                          icon: Icons.phone_outlined,
                          hint: '+234 XXX XXX XXXX',
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 24),
                        _buildPlatinumTextField(
                          controller: _organizationController,
                          label: 'Organization',
                          icon: Icons.business_outlined,
                          hint: 'Company or Institution (Optional)',
                        ),
                      ],

                      if (_isLoginMode) ...[
                        _buildPlatinumTextField(
                          controller: _passwordController,
                          label: 'Password',
                          icon: Icons.lock_outline_rounded,
                          hint: '••••••••',
                          obscureText: true,
                          isFocused: _passwordFocused,
                          onFocusChange: (focused) =>
                              setState(() => _passwordFocused = focused),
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

  // 📝 PLATINUM TEXT FIELD - Luxury input field
  Widget _buildPlatinumTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hint,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    bool isFocused = false,
    Function(bool)? onFocusChange,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          transform: Matrix4.identity()
            ..translate(0.0, isFocused ? -2.0 : 0.0),
          child: Text(
            label.toUpperCase(),
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isFocused ? imperialGold : sapphireBlue,
              letterSpacing: 1.8,
            ),
          ),
        ),
        const SizedBox(height: 12),
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(isFocused ? 0.2 : 0.12),
                Colors.white.withOpacity(isFocused ? 0.15 : 0.08),
              ],
            ),
            border: Border.all(
              width: isFocused ? 2 : 1,
              color: isFocused
                  ? imperialGold.withOpacity(0.6)
                  : Colors.white.withOpacity(0.25),
            ),
            boxShadow: isFocused
                ? [
                    BoxShadow(
                      color: imperialGold.withOpacity(0.2),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ]
                : [],
          ),
          child: Focus(
            onFocusChange: onFocusChange,
            child: TextField(
              controller: controller,
              obscureText: obscureText,
              keyboardType: keyboardType,
              style: GoogleFonts.inter(
                color: ivoryWhite,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                prefixIcon: Icon(
                  icon,
                  color: isFocused ? imperialGold : sapphireBlue,
                  size: 22,
                ),
                hintText: hint,
                hintStyle: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.35),
                  fontSize: 15,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // 🎯 PRESTIGE TIER SYSTEM
  Widget _buildPrestigeTierSystem() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: LinearGradient(
                  colors: [imperialGold, emeraldPride],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [imperialGold, sapphireBlue, emeraldPride],
                    ).createShader(bounds),
                    child: Text(
                      'SELECT YOUR TIER',
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choose your experience level',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: ivoryWhite.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        ..._tiers.entries.map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: _buildPrestigeTierCard(entry.key, entry.value),
          ),
        ),
      ],
    );
  }

  // 💎 PRESTIGE TIER CARD
  Widget _buildPrestigeTierCard(String tier, Map<String, dynamic> details) {
    final isSelected = _selectedTier == tier;

    return AnimatedBuilder(
      animation: Listenable.merge([_glowPulseController, _shimmerController]),
      builder: (context, child) {
        return GestureDetector(
          onTap: () => setState(() => _selectedTier = tier),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            transform: Matrix4.identity()
              ..translate(0.0, isSelected ? -6.0 : 0.0)
              ..scale(isSelected ? 1.02 : 1.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: (details['glowColor'] as Color).withOpacity(
                    isSelected
                        ? 0.4 + _glowPulseController.value * 0.25
                        : 0.15,
                  ),
                  blurRadius: isSelected ? 35 : 20,
                  spreadRadius: isSelected ? 5 : 0,
                  offset: Offset(0, isSelected ? 12 : 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: isSelected
                        ? details['gradient']
                        : LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.15),
                              Colors.white.withOpacity(0.08),
                            ],
                          ),
                    border: Border.all(
                      width: isSelected ? 2.5 : 1.5,
                      color: isSelected
                          ? (details['glowColor'] as Color).withOpacity(0.7)
                          : Colors.white.withOpacity(0.25),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          // Icon Container
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              color: isSelected
                                  ? Colors.white.withOpacity(0.25)
                                  : (details['glowColor'] as Color)
                                      .withOpacity(0.2),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.white.withOpacity(0.4)
                                    : (details['glowColor'] as Color)
                                        .withOpacity(0.3),
                                width: 2,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.3),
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
                              size: 34,
                            ),
                          ),
                          const SizedBox(width: 18),

                          // Tier Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      tier.toUpperCase(),
                                      style: GoogleFonts.poppins(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        letterSpacing: 1.5,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      details['badge'],
                                      style: const TextStyle(fontSize: 20),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isSelected
                                          ? Colors.white.withOpacity(0.3)
                                          : Colors.transparent,
                                    ),
                                  ),
                                  child: Text(
                                    details['name'],
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      letterSpacing: 1.2,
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
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                              if (isSelected)
                                Container(
                                  margin: const EdgeInsets.only(top: 6),
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.6),
                                        blurRadius: 12,
                                        spreadRadius: 3,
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

                      // Subtitle
                      Text(
                        details['subtitle'],
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Features
                      ...List.generate(
                        (details['features'] as List).length,
                        (index) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: isSelected
                                    ? Colors.white.withOpacity(0.9)
                                    : (details['accentColor'] as Color),
                                size: 18,
                              ),
                              const SizedBox(width: 12),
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

  // ⚡ PRESTIGE ACTION BUTTON
  Widget _buildPrestigeActionButton() {
    return AnimatedBuilder(
      animation: Listenable.merge([_shimmerController, _glowPulseController]),
      builder: (context, child) {
        return Container(
          width: double.infinity,
          height: 66,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: _isLoginMode
                ? LinearGradient(
                    colors: [sapphireBlue, royalBlue, const Color(0xFF1E3A8A)],
                  )
                : LinearGradient(
                    colors: [imperialGold, champagneGold, emeraldPride],
                  ),
            boxShadow: [
              BoxShadow(
                color: (_isLoginMode ? sapphireBlue : imperialGold)
                    .withOpacity(0.5 + _glowPulseController.value * 0.2),
                blurRadius: 35,
                spreadRadius: 3,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _handleAuthentication,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _isLoginMode
                      ? 'ENTER DIGITAL NIGERIA'
                      : 'PROCEED TO SECURE PAYMENT',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: _isLoginMode ? ivoryWhite : midnight,
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  _isLoginMode
                      ? Icons.arrow_forward_rounded
                      : Icons.payment_rounded,
                  color: _isLoginMode ? ivoryWhite : midnight,
                  size: 24,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 🔑 FOOTER NAVIGATION
  Widget _buildFooterNavigation() {
    return Column(
      children: [
        TextButton.icon(
          onPressed: () => setState(() => _showTokenModal = true),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          ),
          icon: Icon(Icons.vpn_key_rounded, color: neonCyan, size: 22),
          label: Text(
            'ACCESS WITH TOKEN',
            style: GoogleFonts.inter(
              color: neonCyan,
              fontWeight: FontWeight.w700,
              fontSize: 14,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _isLoginMode ? 'New attendee?' : 'Already registered?',
              style: GoogleFonts.inter(
                color: ivoryWhite.withOpacity(0.6),
                fontSize: 14,
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _isLoginMode = !_isLoginMode),
              child: Text(
                _isLoginMode ? 'Create Account' : 'Sign In',
                style: GoogleFonts.inter(
                  color: imperialGold,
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

  // 🎭 HOLOGRAM SCANNER OVERLAY
  Widget _buildHologramScannerOverlay() {
    return AnimatedBuilder(
      animation: _scanLineController,
      builder: (context, child) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            color: Colors.black.withOpacity(0.88),
            child: Center(
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    width: 3,
                    color: Color.lerp(
                      neonCyan,
                      imperialGold,
                      _scanLineController.value,
                    )!,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: neonCyan.withOpacity(_scanLineController.value),
                      blurRadius: 50,
                      spreadRadius: 15,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        painter: HologramGridPainter(
                          progress: _scanLineController.value,
                        ),
                        size: const Size(320, 320),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.qr_code_scanner_rounded,
                            color: neonCyan,
                            size: 90,
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'HOLOGRAM ACTIVE',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: neonCyan,
                              letterSpacing: 3,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Position badge in frame',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: ivoryWhite.withOpacity(0.8),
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

  // 🔑 TOKEN VAULT MODAL
  Widget _buildTokenVaultModal() {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
      child: Container(
        color: Colors.black.withOpacity(0.92),
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(32),
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(36),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  imperialGold.withOpacity(0.35),
                  sapphireBlue.withOpacity(0.25),
                  emeraldPride.withOpacity(0.3),
                ],
              ),
              border: Border.all(
                width: 2.5,
                color: imperialGold.withOpacity(0.6),
              ),
              boxShadow: [
                BoxShadow(
                  color: imperialGold.withOpacity(0.35),
                  blurRadius: 50,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [imperialGold, champagneGold],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: imperialGold.withOpacity(0.6),
                        blurRadius: 35,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.vpn_key_rounded,
                    color: midnight,
                    size: 50,
                  ),
                ),
                const SizedBox(height: 28),
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [imperialGold, platinumGold, sapphireBlue],
                  ).createShader(bounds),
                  child: Text(
                    'ACCESS TOKEN',
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 2.5,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Enter your unique access code',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: ivoryWhite.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 32),
                TextField(
                  controller: _tokenController,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: ivoryWhite,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 4,
                  ),
                  decoration: InputDecoration(
                    hintText: 'XXXX-XXXX-XXXX',
                    hintStyle: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.25),
                      letterSpacing: 4,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: imperialGold, width: 2),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(
                        color: imperialGold.withOpacity(0.5),
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: imperialGold, width: 2.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 22,
                      horizontal: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 36),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () =>
                            setState(() => _showTokenModal = false),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                        ),
                        child: Text(
                          'CANCEL',
                          style: GoogleFonts.inter(
                            color: ivoryWhite.withOpacity(0.7),
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() => _showTokenModal = false);
                          _showPrestigeNotification(
                            'Token Verified',
                            'Access granted successfully',
                            isSuccess: true,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: imperialGold,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 8,
                        ),
                        child: Text(
                          'VALIDATE',
                          style: GoogleFonts.poppins(
                            color: midnight,
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                            letterSpacing: 1.5,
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

// 🌌 COSMIC PARTICLE PAINTER
class CosmicParticlePainter extends CustomPainter {
  final double particleProgress;
  final double floatIntensity;

  CosmicParticlePainter({
    required this.particleProgress,
    required this.floatIntensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Cosmic particles
    for (int i = 0; i < 80; i++) {
      final x = (size.width * (i % 10) / 10) +
          sin(particleProgress * 2 * pi + i) * 30;
      final y = (size.height * (i / 80)) +
          cos(particleProgress * pi + i + floatIntensity) * 40;

      final colors = [
        const Color(0xFFFFB800),
        const Color(0xFF0EA5E9),
        const Color(0xFF059669),
        const Color(0xFF06D6A0),
      ];

      paint.color = colors[i % 4]
          .withOpacity(0.15 + sin(particleProgress * pi + i) * 0.15);

      canvas.drawCircle(
        Offset(x % size.width, y % size.height),
        1.5 + cos(particleProgress * pi + i) * 1.2,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CosmicParticlePainter oldDelegate) => true;
}

// ⚡ AFRO-TECH CIRCUIT PAINTER
class AfroTechCircuitPainter extends CustomPainter {
  final double progress;
  final double opacity;

  AfroTechCircuitPainter({
    required this.progress,
    required this.opacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // African geometric patterns
    paint.color = const Color(0xFFFFB800).withOpacity(opacity);

    for (int row = 0; row < 15; row++) {
      final y = size.height * (row / 15);
      final offset = sin(progress * 2 * pi + row) * 20;

      final path = Path();
      for (double x = 0; x < size.width; x += 50) {
        if (x == 0) {
          path.moveTo(x, y + offset);
        } else {
          path.lineTo(x, y + offset + (x % 100 == 0 ? 25 : -25));
        }
      }
      canvas.drawPath(path, paint);
    }

    // Circuit nodes
    paint.style = PaintingStyle.fill;
    paint.color = const Color(0xFF0EA5E9).withOpacity(opacity * 0.8);

    for (int i = 0; i < 12; i++) {
      final x = size.width * ((i % 4) / 4) + 60;
      final y = size.height * (i / 12) + sin(progress * 2 * pi + i) * 35;

      canvas.drawCircle(Offset(x, y), 4, paint);
    }
  }

  @override
  bool shouldRepaint(AfroTechCircuitPainter oldDelegate) => true;
}

// 🔍 HOLOGRAM GRID PAINTER
class HologramGridPainter extends CustomPainter {
  final double progress;

  HologramGridPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFF06D6A0).withOpacity(0.35)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Grid
    for (double x = 0; x < size.width; x += 25) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    for (double y = 0; y < size.height; y += 25) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Scan line
    final scanPaint = Paint()
      ..color = const Color(0xFFFFB800).withOpacity(0.9)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(0, size.height * progress),
      Offset(size.width, size.height * progress),
      scanPaint,
    );
  }

  @override
  bool shouldRepaint(HologramGridPainter oldDelegate) => true;
}
