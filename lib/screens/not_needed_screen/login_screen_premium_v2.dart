import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'dart:math';
import 'dart:ui';

class LoginScreenPremiumV2 extends StatefulWidget {
  const LoginScreenPremiumV2({super.key});

  @override
  State<LoginScreenPremiumV2> createState() => _LoginScreenPremiumV2State();
}

class _LoginScreenPremiumV2State extends State<LoginScreenPremiumV2>
    with TickerProviderStateMixin {
  late AnimationController _particleController;
  late AnimationController _glowController;
  late AnimationController _fadeController;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();

  bool _isLoginMode = true;
  bool _showTokenModal = false;
  String _selectedTier = 'Delegate';

  final Map<String, Map<String, dynamic>> _tiers = {
    'VIP': {
      'price': '₦500,000',
      'color': const Color(0xFFFFD700),
      'gradient': const LinearGradient(
        colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
      ),
      'features': [
        'Executive Access',
        'Private Networking Suite',
        'VIP Lounge & Dining',
        'Front-Row Seating',
        'Exclusive Masterclasses',
      ],
    },
    'Delegate': {
      'price': '₦150,000',
      'color': const Color(0xFFC0C0C0),
      'gradient': const LinearGradient(
        colors: [Color(0xFFC0C0C0), Color(0xFFA8A8A8)],
      ),
      'features': [
        'Full Conference Access',
        'Networking Sessions',
        'Workshop Participation',
        'Digital Resource Kit',
        'Certificate of Attendance',
      ],
    },
    'Visitor': {
      'price': '₦10,000',
      'color': const Color(0xFFCD7F32),
      'gradient': const LinearGradient(
        colors: [Color(0xFFCD7F32), Color(0xFFB8860B)],
      ),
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
    _particleController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    _glowController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _particleController.dispose();
    _glowController.dispose();
    _fadeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _scanQRCode() async {
    try {
      String barcodeScanRes = await FlutterBarcodeScanner.scanBarcode(
        '#FFD700',
        'Cancel',
        true,
        ScanMode.QR,
      );
      if (barcodeScanRes != '-1') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Badge Verified: $barcodeScanRes',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: const Color(0xFFFFD700),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Unable to scan badge',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _handlePayment() {
    final tierPrice = _tiers[_selectedTier]!['price'];
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Processing payment of $tierPrice via Paystack...',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: const Color(0xFF1E3A8A),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  void _handleSubmit() {
    if (_isLoginMode) {
      if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
        _showError('Please enter your credentials');
        return;
      }
      _showSuccess('Welcome back to Digital Nigeria 2025!');
    } else {
      if (_nameController.text.isEmpty ||
          _emailController.text.isEmpty ||
          _phoneController.text.isEmpty) {
        _showError('Please complete all registration fields');
        return;
      }
      _showSuccess('Registration successful! Welcome to Digital Nigeria 2025');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message, style: GoogleFonts.poppins()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showSuccess(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message, style: GoogleFonts.poppins()),
          backgroundColor: const Color(0xFFFFD700),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Premium Background
          _buildPremiumBackground(),

          // Main Content
          SafeArea(
            child: FadeTransition(
              opacity: _fadeController,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  children: [
                    const SizedBox(height: 40),

                    // Premium Header
                    _buildPremiumHeader(),

                    const SizedBox(height: 40),

                    // QR Scanner Section
                    _buildQRScannerSection(),

                    const SizedBox(height: 30),

                    // Login/Registration Form
                    _buildPremiumForm(),

                    const SizedBox(height: 30),

                    // Tier Selection (Registration Mode)
                    if (!_isLoginMode) _buildTierSelection(),

                    if (!_isLoginMode) const SizedBox(height: 30),

                    // Action Buttons
                    _buildActionButtons(),

                    const SizedBox(height: 20),

                    // Mode Toggle
                    _buildModeToggle(),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),

          // Token Modal
          if (_showTokenModal) _buildTokenModal(),
        ],
      ),
    );
  }

  Widget _buildPremiumBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F172A), // Deep navy
            Color(0xFF1E3A8A), // Royal blue
            Color(0xFF312E81), // Deep indigo
            Color(0xFF1E293B), // Slate
          ],
          stops: [0.0, 0.3, 0.7, 1.0],
        ),
      ),
      child: AnimatedBuilder(
        animation: _particleController,
        builder: (context, child) {
          return CustomPaint(
            painter: PremiumParticlePainter(
              animation: _particleController.value,
              glowIntensity: _glowController.value,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }

  Widget _buildPremiumHeader() {
    return Column(
      children: [
        // Glowing Logo
        AnimatedBuilder(
          animation: _glowController,
          builder: (context, child) {
            return Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD700)
                        .withOpacity(0.3 + _glowController.value * 0.3),
                    blurRadius: 30,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: const Icon(
                Icons.diamond,
                size: 50,
                color: Colors.white,
              ),
            );
          },
        ),

        const SizedBox(height: 20),

        // Event Title
        Text(
          'DIGITAL NIGERIA 2025',
          style: GoogleFonts.poppins(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            foreground: Paint()
              ..shader = const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
              ).createShader(const Rect.fromLTWH(0, 0, 400, 70)),
            shadows: [
              Shadow(
                color: const Color(0xFFFFD700).withOpacity(0.5),
                blurRadius: 15,
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Innovating the Future',
          style: GoogleFonts.inter(
            fontSize: 16,
            color: Colors.white70,
            letterSpacing: 2,
            fontWeight: FontWeight.w300,
          ),
        ),
      ],
    );
  }

  Widget _buildQRScannerSection() {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Color.lerp(
                const Color(0xFFFFD700),
                const Color(0xFFFFA500),
                _glowController.value,
              )!,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFD700)
                    .withOpacity(0.2 + _glowController.value * 0.2),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(
                Icons.qr_code_scanner,
                size: 48,
                color: const Color(0xFFFFD700),
              ),
              const SizedBox(height: 12),
              Text(
                'INSTANT BADGE ACCESS',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _scanQRCode,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: const Color(0xFFFFD700),
                  side: const BorderSide(color: Color(0xFFFFD700), width: 1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
                child: Text(
                  'SCAN BADGE',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPremiumForm() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.15),
                Colors.white.withOpacity(0.05),
              ],
            ),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isLoginMode ? 'EXECUTIVE LOGIN' : 'VIP REGISTRATION',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFFFD700),
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 24),

              // Name field (registration only)
              if (!_isLoginMode) ...[
                _buildPremiumTextField(
                  controller: _nameController,
                  label: 'Full Name',
                  icon: Icons.person_outline,
                ),
                const SizedBox(height: 16),
              ],

              // Email field
              _buildPremiumTextField(
                controller: _emailController,
                label: 'Email Address',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),

              // Phone field (registration only)
              if (!_isLoginMode) ...[
                _buildPremiumTextField(
                  controller: _phoneController,
                  label: 'Phone Number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
              ],

              // Password field (login only)
              if (_isLoginMode) ...[
                _buildPremiumTextField(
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
    );
  }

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
            color: const Color(0xFFFFD700),
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 16,
            ),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: const Color(0xFFFFD700)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTierSelection() {
    return Column(
      children: [
        Text(
          'SELECT YOUR TIER',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFFFFD700),
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        ..._tiers.entries.map((entry) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildTierCard(entry.key, entry.value),
            )),
      ],
    );
  }

  Widget _buildTierCard(String tier, Map<String, dynamic> details) {
    final isSelected = _selectedTier == tier;

    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return GestureDetector(
          onTap: () => setState(() => _selectedTier = tier),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: isSelected
                      ? details['gradient']
                      : LinearGradient(
                          colors: [
                            Colors.white.withOpacity(0.1),
                            Colors.white.withOpacity(0.05),
                          ],
                        ),
                  border: Border.all(
                    color: isSelected
                        ? details['color'].withOpacity(0.8)
                        : Colors.white.withOpacity(0.2),
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: details['color']
                                .withOpacity(0.3 + _glowController.value * 0.3),
                            blurRadius: 25,
                            spreadRadius: 5,
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          tier == 'VIP'
                              ? Icons.diamond
                              : tier == 'Delegate'
                                  ? Icons.workspace_premium
                                  : Icons.badge,
                          color: isSelected ? Colors.white : details['color'],
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tier.toUpperCase(),
                                style: GoogleFonts.poppins(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? Colors.white
                                      : details['color'],
                                ),
                              ),
                              Text(
                                details['price'],
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Icon(
                              Icons.check,
                              color: details['color'],
                              size: 20,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...List.generate(
                      (details['features'] as List).length,
                      (index) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: isSelected
                                  ? Colors.white70
                                  : details['color'].withOpacity(0.7),
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                details['features'][index],
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: Colors.white.withOpacity(0.9),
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
        );
      },
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Main Action Button
        AnimatedBuilder(
          animation: _glowController,
          builder: (context, child) {
            return Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD700)
                        .withOpacity(0.4 + _glowController.value * 0.3),
                    blurRadius: 25,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _isLoginMode ? _handleSubmit : _handlePayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  _isLoginMode ? 'ACCESS SUMMIT' : 'PROCEED TO PAYMENT',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 16),

        // Token Entry Button
        TextButton.icon(
          onPressed: () => setState(() => _showTokenModal = true),
          icon: const Icon(Icons.vpn_key, color: Color(0xFFFFD700)),
          label: Text(
            'ENTER ACCESS TOKEN',
            style: GoogleFonts.inter(
              color: const Color(0xFFFFD700),
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModeToggle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          _isLoginMode
              ? 'Don\'t have an account?'
              : 'Already registered?',
          style: GoogleFonts.inter(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        TextButton(
          onPressed: () {
            setState(() {
              _isLoginMode = !_isLoginMode;
            });
          },
          child: Text(
            _isLoginMode ? 'Register Now' : 'Login',
            style: GoogleFonts.poppins(
              color: const Color(0xFFFFD700),
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTokenModal() {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        color: Colors.black.withOpacity(0.6),
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(32),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.2),
                  Colors.white.withOpacity(0.1),
                ],
              ),
              border: Border.all(
                color: const Color(0xFFFFD700),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFD700).withOpacity(0.3),
                  blurRadius: 30,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                    ),
                  ),
                  child: const Icon(
                    Icons.vpn_key,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'ACCESS TOKEN',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFFFD700),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _tokenController,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter your unique token',
                    hintStyle: GoogleFonts.inter(
                      color: Colors.white54,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFFFFD700),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFFFFD700),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => setState(() => _showTokenModal = false),
                        child: Text(
                          'CANCEL',
                          style: GoogleFonts.poppins(
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() => _showTokenModal = false);
                          _showSuccess('Token validated successfully!');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFD700),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          'VALIDATE',
                          style: GoogleFonts.poppins(
                            color: const Color(0xFF0F172A),
                            fontWeight: FontWeight.w600,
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

class PremiumParticlePainter extends CustomPainter {
  final double animation;
  final double glowIntensity;

  PremiumParticlePainter({
    required this.animation,
    required this.glowIntensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(42);

    // Draw golden particles
    for (int i = 0; i < 50; i++) {
      final x = size.width * random.nextDouble();
      final baseY = size.height * random.nextDouble();
      final y = baseY + sin(animation * 2 * pi + i) * 20;

      final paint = Paint()
        ..color = Color(0xFFFFD700).withOpacity(
          0.1 + glowIntensity * 0.3 * random.nextDouble(),
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      canvas.drawCircle(
        Offset(x, y),
        1 + random.nextDouble() * 2,
        paint,
      );
    }

    // Draw flowing lines
    final linePaint = Paint()
      ..color = const Color(0xFFFFD700).withOpacity(0.1)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 5; i++) {
      final path = Path();
      final startX = size.width * (i / 5.0);
      final startY = size.height * (0.2 + sin(animation * 2 * pi + i) * 0.3);

      path.moveTo(startX, startY);

      for (double j = 0; j < 1; j += 0.1) {
        final x = startX + j * size.width * 0.3;
        final y = startY + sin(animation * 2 * pi + i + j * 5) * 30;
        path.lineTo(x, y);
      }

      canvas.drawPath(path, linePaint);
    }
  }

  @override
  bool shouldRepaint(PremiumParticlePainter oldDelegate) => true;
}
