import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'dart:math';
import 'dart:ui';

class LoginScreenAfrofuturistic extends StatefulWidget {
  const LoginScreenAfrofuturistic({super.key});

  @override
  State<LoginScreenAfrofuturistic> createState() => _LoginScreenAfrofuturisticState();
}

class _LoginScreenAfrofuturisticState extends State<LoginScreenAfrofuturistic>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late AnimationController _glowController;
  late AnimationController _patternController;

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
        colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
      ),
      'features': [
        'Executive Access',
        'Private Networking',
        'VIP Lounge & Dining',
        'Premium Sessions',
        'Exclusive Materials',
      ],
    },
    'Delegate': {
      'price': '₦150,000',
      'color': const Color(0xFF10B981),
      'gradient': const LinearGradient(
        colors: [Color(0xFF10B981), Color(0xFF059669)],
      ),
      'features': [
        'Full Conference Access',
        'Networking Sessions',
        'Workshop Participation',
        'Digital Resources',
        'Certificate',
      ],
    },
    'Visitor': {
      'price': '₦10,000',
      'color': const Color(0xFF06B6D4),
      'gradient': const LinearGradient(
        colors: [Color(0xFF06B6D4), Color(0xFF0891B2)],
      ),
      'features': [
        'Exhibition Access',
        'General Sessions',
        'Networking Lounge',
        'Event Materials',
      ],
    },
  };

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat(reverse: true);

    _waveController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();

    _glowController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _patternController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    _glowController.dispose();
    _patternController.dispose();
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
        '#10B981',
        'Cancel',
        true,
        ScanMode.QR,
      );
      if (barcodeScanRes != '-1' && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Badge Verified: $barcodeScanRes',
              style: GoogleFonts.inter(color: Colors.white),
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Unable to scan badge',
              style: GoogleFonts.inter(color: Colors.white),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _handleSubmit() {
    if (_isLoginMode) {
      if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
        _showMessage('Please enter your credentials', isError: true);
        return;
      }
      _showMessage('Welcome to Africa\'s Digital Renaissance!', isError: false);
    } else {
      if (_nameController.text.isEmpty ||
          _emailController.text.isEmpty ||
          _phoneController.text.isEmpty) {
        _showMessage('Please complete all fields', isError: true);
        return;
      }
      _showMessage('Registration successful!', isError: false);
    }
  }

  void _handlePayment() {
    final tierPrice = _tiers[_selectedTier]!['price'];
    _showMessage('Processing payment of $tierPrice via Paystack...', isError: false);
  }

  void _showMessage(String message, {required bool isError}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message, style: GoogleFonts.inter(color: Colors.white)),
          backgroundColor: isError ? Colors.red : const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Afro-futuristic Background
          _buildAfroBackground(),

          // Main Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  const SizedBox(height: 40),

                  // Event Banner
                  _buildEventBanner(),

                  const SizedBox(height: 40),

                  // QR Scanner Section
                  _buildQRScanner(),

                  const SizedBox(height: 32),

                  // Login/Registration Form
                  _buildForm(),

                  if (!_isLoginMode) ...[
                    const SizedBox(height: 32),
                    _buildTierCards(),
                  ],

                  const SizedBox(height: 32),

                  // Action Button
                  _buildActionButton(),

                  const SizedBox(height: 24),

                  // Mode Toggle & Token
                  _buildBottomActions(),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),

          // Token Modal
          if (_showTokenModal) _buildTokenModal(),
        ],
      ),
    );
  }

  Widget _buildAfroBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0A0A0A), // Deep black
            Color(0xFF1A1A1A),
            Color(0xFF0D4429), // Dark emerald
            Color(0xFF1A1A1A),
          ],
          stops: [0.0, 0.3, 0.6, 1.0],
        ),
      ),
      child: AnimatedBuilder(
        animation: _patternController,
        builder: (context, child) {
          return CustomPaint(
            painter: AdirePatternPainter(
              animation: _patternController.value,
              pulseIntensity: _pulseController.value,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }

  Widget _buildEventBanner() {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [
                const Color(0xFF10B981).withOpacity(0.2),
                const Color(0xFFFFD700).withOpacity(0.1),
              ],
            ),
            border: Border.all(
              color: Color.lerp(
                const Color(0xFF10B981),
                const Color(0xFFFFD700),
                _glowController.value,
              )!,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF10B981).withOpacity(_glowController.value * 0.4),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.star,
                    color: const Color(0xFFFFD700),
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'DIGITAL NIGERIA 2025',
                    style: GoogleFonts.orbitron(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFFFD700),
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.star,
                    color: const Color(0xFFFFD700),
                    size: 24,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Africa\'s Innovation Renaissance',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: const Color(0xFF10B981),
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQRScanner() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return GestureDetector(
          onTap: _scanQRCode,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF06B6D4).withOpacity(0.2),
                  const Color(0xFF10B981).withOpacity(0.1),
                ],
              ),
              border: Border.all(
                color: const Color(0xFF06B6D4),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF06B6D4).withOpacity(_pulseController.value * 0.6),
                  blurRadius: 20 + _pulseController.value * 10,
                  spreadRadius: 5 + _pulseController.value * 5,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.qr_code_scanner,
                  color: const Color(0xFF06B6D4),
                  size: 32,
                ),
                const SizedBox(width: 12),
                Text(
                  'SCAN BADGE QR',
                  style: GoogleFonts.orbitron(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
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

  Widget _buildForm() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.black.withOpacity(0.6),
        border: Border.all(
          color: const Color(0xFF10B981).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isLoginMode ? 'SIGN IN' : 'CREATE ACCOUNT',
            style: GoogleFonts.orbitron(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFFFD700),
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 24),

          if (!_isLoginMode) ...[
            _buildTextField(
              controller: _nameController,
              label: 'Full Name',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 16),
          ],

          _buildTextField(
            controller: _emailController,
            label: 'Email',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),

          const SizedBox(height: 16),

          if (!_isLoginMode) ...[
            _buildTextField(
              controller: _phoneController,
              label: 'Phone',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
          ],

          if (_isLoginMode) ...[
            _buildTextField(
              controller: _passwordController,
              label: 'Password',
              icon: Icons.lock_outline,
              obscureText: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTextField({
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
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF10B981),
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF10B981).withOpacity(0.4),
              width: 1,
            ),
            color: Colors.black.withOpacity(0.3),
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
              prefixIcon: Icon(icon, color: const Color(0xFF10B981)),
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

  Widget _buildTierCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SELECT YOUR TIER',
          style: GoogleFonts.orbitron(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFFFFD700),
            letterSpacing: 2,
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
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: isSelected
                  ? details['gradient']
                  : LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.6),
                        Colors.black.withOpacity(0.4),
                      ],
                    ),
              border: Border.all(
                color: isSelected
                    ? details['color']
                    : details['color'].withOpacity(0.3),
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: details['color'].withOpacity(_glowController.value * 0.6),
                        blurRadius: 20 + _glowController.value * 10,
                        spreadRadius: 3,
                      ),
                    ]
                  : null,
            ),
            child: CustomPaint(
              painter: AdireCardPainter(
                color: details['color'].withOpacity(0.2),
                isActive: isSelected,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withOpacity(0.2)
                              : details['color'].withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          tier == 'VIP'
                              ? Icons.diamond
                              : tier == 'Delegate'
                                  ? Icons.workspace_premium
                                  : Icons.badge,
                          color: isSelected ? Colors.white : details['color'],
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tier.toUpperCase(),
                              style: GoogleFonts.orbitron(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : details['color'],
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
                        Icon(
                          Icons.check_circle,
                          color: Colors.white,
                          size: 28,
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
                            Icons.check_circle_outline,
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
        );
      },
    );
  }

  Widget _buildActionButton() {
    return AnimatedBuilder(
      animation: _waveController,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xFF10B981), Color(0xFFFFD700)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF10B981).withOpacity(0.4),
                blurRadius: 20,
                spreadRadius: 2,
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
              _isLoginMode ? 'ENTER THE RENAISSANCE' : 'PROCEED TO PAYMENT',
              style: GoogleFonts.orbitron(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
                letterSpacing: 1.5,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomActions() {
    return Column(
      children: [
        TextButton.icon(
          onPressed: () => setState(() => _showTokenModal = true),
          icon: const Icon(Icons.vpn_key, color: Color(0xFF06B6D4)),
          label: Text(
            'ENTER ACCESS TOKEN',
            style: GoogleFonts.inter(
              color: const Color(0xFF06B6D4),
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _isLoginMode ? 'New here?' : 'Already registered?',
              style: GoogleFonts.inter(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _isLoginMode = !_isLoginMode),
              child: Text(
                _isLoginMode ? 'Create Account' : 'Sign In',
                style: GoogleFonts.inter(
                  color: const Color(0xFFFFD700),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTokenModal() {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        color: Colors.black.withOpacity(0.7),
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(32),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF10B981).withOpacity(0.3),
                  Colors.black.withOpacity(0.8),
                ],
              ),
              border: Border.all(
                color: const Color(0xFFFFD700),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF10B981).withOpacity(0.3),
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
                      colors: [Color(0xFFFFD700), Color(0xFF10B981)],
                    ),
                  ),
                  child: const Icon(
                    Icons.vpn_key,
                    color: Colors.black,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'ACCESS TOKEN',
                  style: GoogleFonts.orbitron(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFFFD700),
                    letterSpacing: 2,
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
                    hintStyle: GoogleFonts.inter(color: Colors.white54),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF10B981)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF10B981)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFFFD700), width: 2),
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
                          style: GoogleFonts.inter(color: Colors.white70),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() => _showTokenModal = false);
                          _showMessage('Token validated!', isError: false);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          'VALIDATE',
                          style: GoogleFonts.orbitron(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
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

// Adire Pattern Painter
class AdirePatternPainter extends CustomPainter {
  final double animation;
  final double pulseIntensity;

  AdirePatternPainter({
    required this.animation,
    required this.pulseIntensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF10B981).withOpacity(0.15)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw geometric Adire-inspired patterns
    for (int i = 0; i < 8; i++) {
      final y = size.height * (i / 8.0);
      final offset = sin(animation * 2 * pi + i) * 20;

      // Zigzag pattern
      final path = Path();
      for (double x = 0; x < size.width; x += 30) {
        if (x == 0) {
          path.moveTo(x, y + offset);
        } else {
          path.lineTo(x, y + offset + (x % 60 == 0 ? 15 : -15));
        }
      }
      canvas.drawPath(path, paint);
    }

    // Circular tribal motifs
    final circlePaint = Paint()
      ..color = const Color(0xFFFFD700).withOpacity(0.1 + pulseIntensity * 0.15)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 5; i++) {
      final x = size.width * (0.2 + i * 0.15);
      final y = size.height * (0.3 + sin(animation * 2 * pi + i) * 0.3);
      canvas.drawCircle(Offset(x, y), 5 + pulseIntensity * 3, circlePaint);
    }
  }

  @override
  bool shouldRepaint(AdirePatternPainter oldDelegate) => true;
}

// Adire Card Pattern Painter
class AdireCardPainter extends CustomPainter {
  final Color color;
  final bool isActive;

  AdireCardPainter({required this.color, required this.isActive});

  @override
  void paint(Canvas canvas, Size size) {
    if (!isActive) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Diamond pattern
    for (double x = 0; x < size.width; x += 40) {
      for (double y = 0; y < size.height; y += 40) {
        final path = Path()
          ..moveTo(x + 20, y)
          ..lineTo(x + 40, y + 20)
          ..lineTo(x + 20, y + 40)
          ..lineTo(x, y + 20)
          ..close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(AdireCardPainter oldDelegate) => false;
}
