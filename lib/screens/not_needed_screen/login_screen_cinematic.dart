import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'dart:math';
import 'dart:ui';

class LoginScreenCinematic extends StatefulWidget {
  const LoginScreenCinematic({super.key});

  @override
  State<LoginScreenCinematic> createState() => _LoginScreenCinematicState();
}

class _LoginScreenCinematicState extends State<LoginScreenCinematic>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _floatController;
  late AnimationController _parallaxController;
  late AnimationController _depthController;
  late AnimationController _hologramController;
  late AnimationController _glowController;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();

  bool _isLoginMode = true;
  bool _showTokenModal = false;
  bool _showHologramScanner = false;
  String _selectedTier = 'Delegate';

  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;

  final Map<String, Map<String, dynamic>> _tiers = {
    'VIP': {
      'price': '₦500,000',
      'color': const Color(0xFF8B5CF6),
      'depth': 1.0,
      'icon': Icons.diamond,
      'features': [
        'Executive VIP Access',
        'Private Networking Suite',
        'Premium Conference Sessions',
        'Luxury Dining Experience',
        'Exclusive Digital Materials',
      ],
    },
    'Delegate': {
      'price': '₦150,000',
      'color': const Color(0xFF3B82F6),
      'depth': 0.8,
      'icon': Icons.workspace_premium,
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
      'color': const Color(0xFF06B6D4),
      'depth': 0.6,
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

    _rotationController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    _floatController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat(reverse: true);

    _parallaxController = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    )..repeat();

    _depthController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _hologramController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _scrollController.addListener(() {
      setState(() {
        _scrollOffset = _scrollController.offset;
      });
    });
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _floatController.dispose();
    _parallaxController.dispose();
    _depthController.dispose();
    _hologramController.dispose();
    _glowController.dispose();
    _scrollController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _scanQRCode() async {
    setState(() => _showHologramScanner = true);
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      String barcodeScanRes = await FlutterBarcodeScanner.scanBarcode(
        '#3B82F6',
        'Close',
        true,
        ScanMode.QR,
      );
      
      setState(() => _showHologramScanner = false);

      if (barcodeScanRes != '-1' && mounted) {
        _showCinematicMessage('✓ Badge Verified Successfully', isError: false);
      }
    } catch (e) {
      setState(() => _showHologramScanner = false);
      if (mounted) {
        _showCinematicMessage('Scanner unavailable', isError: true);
      }
    }
  }

  void _handleSubmit() {
    if (_isLoginMode) {
      if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
        _showCinematicMessage('Please enter credentials', isError: true);
        return;
      }
      _showCinematicMessage('Welcome to the future!', isError: false);
    } else {
      if (_nameController.text.isEmpty || _emailController.text.isEmpty) {
        _showCinematicMessage('Complete all fields', isError: true);
        return;
      }
      _showCinematicMessage('Registration initialized', isError: false);
    }
  }

  void _handlePayment() {
    final tierPrice = _tiers[_selectedTier]!['price'];
    _showCinematicMessage('Processing $tierPrice via Paystack...', isError: false);
  }

  void _showCinematicMessage(String message, {required bool isError}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: isError ? const Color(0xFFEF4444) : const Color(0xFF3B82F6),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.all(20),
          elevation: 8,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Cinematic Parallax Background
          _buildParallaxBackground(),

          // Main Content
          SingleChildScrollView(
            controller: _scrollController,
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 1.5,
              child: Stack(
                children: [
                  // Parallax Event Text
                  _buildParallaxEventText(),

                  // Main UI Container
                  Positioned(
                    top: 100,
                    left: 0,
                    right: 0,
                    child: Column(
                      children: [
                        // Floating 3D Logo
                        _buildFloating3DLogo(),

                        const SizedBox(height: 60),

                        // Glass Panel Container
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Column(
                            children: [
                              // Login/Registration Form
                              _build3DGlassPanel(),

                              const SizedBox(height: 40),

                              // QR Scanner Hologram Button
                              _buildHologramScannerButton(),

                              if (!_isLoginMode) ...[
                                const SizedBox(height: 40),
                                _build3DTierCards(),
                              ],

                              const SizedBox(height: 40),

                              // Cinematic Action Button
                              _buildCinematicButton(),

                              const SizedBox(height: 24),

                              // Mode Toggle
                              _buildModeToggle(),

                              const SizedBox(height: 60),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Hologram Scanner Overlay
          if (_showHologramScanner) _buildHologramOverlay(),

          // Token Modal
          if (_showTokenModal) _buildTokenModal(),
        ],
      ),
    );
  }

  Widget _buildParallaxBackground() {
    return AnimatedBuilder(
      animation: Listenable.merge([_parallaxController, _glowController]),
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF0F172A),
                const Color(0xFF1E1B4B),
                Color.lerp(
                  const Color(0xFF1E3A8A),
                  const Color(0xFF312E81),
                  _glowController.value,
                )!,
                const Color(0xFF0F172A),
              ],
              stops: const [0.0, 0.3, 0.6, 1.0],
            ),
          ),
          child: CustomPaint(
            painter: CinematicParticlePainter(
              animation: _parallaxController.value,
              scrollOffset: _scrollOffset,
              glowIntensity: _glowController.value,
            ),
            child: Container(),
          ),
        );
      },
    );
  }

  Widget _buildParallaxEventText() {
    return AnimatedBuilder(
      animation: _parallaxController,
      builder: (context, child) {
        final offset = _scrollOffset * 0.5;
        return Positioned(
          top: 40 - offset,
          left: 0,
          right: 0,
          child: Opacity(
            opacity: (1 - (_scrollOffset / 300)).clamp(0.0, 1.0),
            child: Transform(
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateX(_scrollOffset * 0.001),
              alignment: Alignment.center,
              child: Column(
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [
                        const Color(0xFF60A5FA),
                        const Color(0xFF8B5CF6),
                        const Color(0xFF06B6D4),
                      ],
                    ).createShader(bounds),
                    child: Text(
                      'DIGITAL NIGERIA 2025',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Powering Tomorrow',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.white70,
                      letterSpacing: 4,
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

  Widget _buildFloating3DLogo() {
    return AnimatedBuilder(
      animation: Listenable.merge([_rotationController, _floatController]),
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, sin(_floatController.value * 2 * pi) * 15),
          child: Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(_rotationController.value * 2 * pi)
              ..rotateZ(sin(_floatController.value * pi) * 0.1),
            alignment: Alignment.center,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF8B5CF6),
                    const Color(0xFF3B82F6),
                    const Color(0xFF06B6D4),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3B82F6).withOpacity(0.6),
                    blurRadius: 40,
                    spreadRadius: 10,
                  ),
                  BoxShadow(
                    color: const Color(0xFF8B5CF6).withOpacity(0.4),
                    blurRadius: 60,
                    spreadRadius: 20,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.event,
                    color: Colors.white,
                    size: 70,
                  ),
                  Positioned(
                    bottom: 20,
                    child: Text(
                      '2025',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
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

  Widget _build3DGlassPanel() {
    return AnimatedBuilder(
      animation: _depthController,
      builder: (context, child) {
        return Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(sin(_depthController.value * pi) * 0.02)
            ..scale(1.0 + _depthController.value * 0.02),
          alignment: Alignment.center,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3B82F6).withOpacity(0.3),
                  blurRadius: 30,
                  spreadRadius: 5,
                  offset: Offset(0, 10 + _depthController.value * 5),
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 20,
                  offset: Offset(0, 15 + _depthController.value * 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.15),
                        Colors.white.withOpacity(0.05),
                      ],
                    ),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: [
                            const Color(0xFF60A5FA),
                            const Color(0xFF8B5CF6),
                          ],
                        ).createShader(bounds),
                        child: Text(
                          _isLoginMode ? 'SIGN IN' : 'CREATE ACCOUNT',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      if (!_isLoginMode) ...[
                        _build3DTextField(
                          controller: _nameController,
                          label: 'Full Name',
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(height: 20),
                      ],

                      _build3DTextField(
                        controller: _emailController,
                        label: 'Email Address',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),

                      const SizedBox(height: 20),

                      if (!_isLoginMode) ...[
                        _build3DTextField(
                          controller: _phoneController,
                          label: 'Phone Number',
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 20),
                      ],

                      if (_isLoginMode) ...[
                        _build3DTextField(
                          controller: _passwordController,
                          label: 'Password',
                          icon: Icons.lock_outline,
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

  Widget _build3DTextField({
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
            color: const Color(0xFF60A5FA),
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.1),
                Colors.white.withOpacity(0.05),
              ],
            ),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF3B82F6).withOpacity(0.1),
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
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: const Color(0xFF60A5FA), size: 22),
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

  Widget _buildHologramScannerButton() {
    return AnimatedBuilder(
      animation: _hologramController,
      builder: (context, child) {
        return GestureDetector(
          onTap: _scanQRCode,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF06B6D4).withOpacity(0.3),
                  const Color(0xFF3B82F6).withOpacity(0.2),
                ],
              ),
              border: Border.all(
                color: Color.lerp(
                  const Color(0xFF06B6D4),
                  const Color(0xFF60A5FA),
                  _hologramController.value,
                )!,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF06B6D4).withOpacity(_hologramController.value * 0.5),
                  blurRadius: 25,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.qr_code_scanner,
                  color: const Color(0xFF06B6D4),
                  size: 28,
                ),
                const SizedBox(width: 12),
                Text(
                  'HOLOGRAM SCANNER',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _build3DTierCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [
              const Color(0xFF60A5FA),
              const Color(0xFF8B5CF6),
            ],
          ).createShader(bounds),
          child: Text(
            'SELECT TIER',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 2,
            ),
          ),
        ),
        const SizedBox(height: 24),
        ..._tiers.entries.map((entry) => Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: _build3DTierCard(entry.key, entry.value),
            )),
      ],
    );
  }

  Widget _build3DTierCard(String tier, Map<String, dynamic> details) {
    final isSelected = _selectedTier == tier;

    return AnimatedBuilder(
      animation: _depthController,
      builder: (context, child) {
        final depth = details['depth'] as double;
        final scale = isSelected ? 1.05 : 1.0;

        return GestureDetector(
          onTap: () => setState(() => _selectedTier = tier),
          child: Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateX(isSelected ? sin(_depthController.value * pi) * 0.03 : 0)
              ..scale(scale),
            alignment: Alignment.center,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: details['color'].withOpacity(isSelected ? 0.4 : 0.2),
                    blurRadius: isSelected ? 30 : 15,
                    spreadRadius: isSelected ? 5 : 0,
                    offset: Offset(0, 10 * depth),
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 20,
                    offset: Offset(0, 15 * depth),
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
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                details['color'].withOpacity(0.4),
                                details['color'].withOpacity(0.2),
                              ],
                            )
                          : LinearGradient(
                              colors: [
                                Colors.white.withOpacity(0.1),
                                Colors.white.withOpacity(0.05),
                              ],
                            ),
                      border: Border.all(
                        color: isSelected
                            ? details['color'].withOpacity(0.6)
                            : Colors.white.withOpacity(0.2),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: LinearGradient(
                                  colors: [
                                    details['color'],
                                    details['color'].withOpacity(0.7),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: details['color'].withOpacity(0.4),
                                    blurRadius: 15,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Icon(
                                details['icon'],
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tier.toUpperCase(),
                                    style: GoogleFonts.spaceGrotesk(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                  Text(
                                    details['price'],
                                    style: GoogleFonts.inter(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: details['color'],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: details['color'],
                                  boxShadow: [
                                    BoxShadow(
                                      color: details['color'].withOpacity(0.5),
                                      blurRadius: 10,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        ...List.generate(
                          (details['features'] as List).length,
                          (index) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: details['color'].withOpacity(0.8),
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    details['features'][index],
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      color: Colors.white.withOpacity(0.9),
                                      fontWeight: FontWeight.w500,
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
          ),
        );
      },
    );
  }

  Widget _buildCinematicButton() {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..scale(1.0 + _glowController.value * 0.03),
          alignment: Alignment.center,
          child: Container(
            width: double.infinity,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF8B5CF6),
                  const Color(0xFF3B82F6),
                  const Color(0xFF06B6D4),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3B82F6).withOpacity(_glowController.value * 0.6),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
                BoxShadow(
                  color: const Color(0xFF8B5CF6).withOpacity(_glowController.value * 0.4),
                  blurRadius: 40,
                  spreadRadius: 8,
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _isLoginMode ? _handleSubmit : _handlePayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: Text(
                _isLoginMode ? 'STEP INTO THE FUTURE' : 'PROCEED TO PAYMENT',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildModeToggle() {
    return Column(
      children: [
        TextButton.icon(
          onPressed: () => setState(() => _showTokenModal = true),
          icon: const Icon(Icons.vpn_key, color: Color(0xFF06B6D4)),
          label: Text(
            'ACCESS TOKEN',
            style: GoogleFonts.inter(
              color: const Color(0xFF06B6D4),
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _isLoginMode ? 'New to Digital Nigeria?' : 'Already registered?',
              style: GoogleFonts.inter(
                color: Colors.white60,
                fontSize: 14,
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _isLoginMode = !_isLoginMode),
              child: Text(
                _isLoginMode ? 'Create Account' : 'Sign In',
                style: GoogleFonts.inter(
                  color: const Color(0xFF60A5FA),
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

  Widget _buildHologramOverlay() {
    return AnimatedBuilder(
      animation: _hologramController,
      builder: (context, child) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            color: Colors.black.withOpacity(0.8),
            child: Center(
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Color.lerp(
                      const Color(0xFF06B6D4),
                      const Color(0xFF60A5FA),
                      _hologramController.value,
                    )!,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF06B6D4).withOpacity(_hologramController.value),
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
                        painter: HologramGridPainter(
                          animation: _hologramController.value,
                        ),
                        size: const Size(300, 300),
                      ),
                      Icon(
                        Icons.qr_code_scanner,
                        color: const Color(0xFF06B6D4),
                        size: 100,
                      ),
                      Positioned(
                        bottom: 40,
                        child: Text(
                          'SCANNING...',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF06B6D4),
                            letterSpacing: 3,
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

  Widget _buildTokenModal() {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
      child: Container(
        color: Colors.black.withOpacity(0.85),
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(32),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF8B5CF6).withOpacity(0.3),
                  const Color(0xFF3B82F6).withOpacity(0.2),
                ],
              ),
              border: Border.all(
                color: const Color(0xFF60A5FA),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3B82F6).withOpacity(0.4),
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
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF8B5CF6),
                        Color(0xFF3B82F6),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF8B5CF6).withOpacity(0.5),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.vpn_key,
                    color: Colors.white,
                    size: 45,
                  ),
                ),
                const SizedBox(height: 24),
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [
                      const Color(0xFF60A5FA),
                      const Color(0xFF8B5CF6),
                    ],
                  ).createShader(bounds),
                  child: Text(
                    'ACCESS TOKEN',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _tokenController,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter unique token',
                    hintStyle: GoogleFonts.inter(color: Colors.white38),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFF60A5FA)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: const Color(0xFF60A5FA).withOpacity(0.5),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: Color(0xFF8B5CF6),
                        width: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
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
                            color: Colors.white60,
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
                          _showCinematicMessage('✓ Token validated', isError: false);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B82F6),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'VALIDATE',
                          style: GoogleFonts.spaceGrotesk(
                            color: Colors.white,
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

// Cinematic Particle Painter
class CinematicParticlePainter extends CustomPainter {
  final double animation;
  final double scrollOffset;
  final double glowIntensity;

  CinematicParticlePainter({
    required this.animation,
    required this.scrollOffset,
    required this.glowIntensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Floating particles with parallax
    for (int i = 0; i < 50; i++) {
      final x = (size.width * (i % 10) / 10) + sin(animation * 2 * pi + i) * 30;
      final y = (size.height * (i / 50)) - (scrollOffset * 0.3) + cos(animation * pi + i) * 20;

      paint.color = Color.lerp(
        const Color(0xFF60A5FA),
        const Color(0xFF8B5CF6),
        (i % 3) / 3,
      )!.withOpacity(0.3 + glowIntensity * 0.3);

      canvas.drawCircle(
        Offset(x % size.width, y % size.height),
        2 + sin(animation * pi + i) * 1.5,
        paint,
      );
    }

    // Grid lines with depth
    final linePaint = Paint()
      ..color = const Color(0xFF60A5FA).withOpacity(0.1)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (double i = 0; i < size.height; i += 50) {
      final y = i - (scrollOffset * 0.2) % 50;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(CinematicParticlePainter oldDelegate) => true;
}

// Hologram Grid Painter
class HologramGridPainter extends CustomPainter {
  final double animation;

  HologramGridPainter({required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF06B6D4).withOpacity(0.3 + animation * 0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Grid
    for (double i = 0; i < size.width; i += 20) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i, size.height),
        paint,
      );
    }

    for (double i = 0; i < size.height; i += 20) {
      canvas.drawLine(
        Offset(0, i),
        Offset(size.width, i),
        paint,
      );
    }

    // Scanning line
    final scanPaint = Paint()
      ..color = const Color(0xFF06B6D4).withOpacity(0.8)
      ..strokeWidth = 3;

    canvas.drawLine(
      Offset(0, size.height * animation),
      Offset(size.width, size.height * animation),
      scanPaint,
    );
  }

  @override
  bool shouldRepaint(HologramGridPainter oldDelegate) => true;
}
