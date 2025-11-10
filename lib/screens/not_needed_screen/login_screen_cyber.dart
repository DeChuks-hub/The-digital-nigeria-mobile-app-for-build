import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'dart:math';
import 'dart:ui';

class LoginScreenCyber extends StatefulWidget {
  const LoginScreenCyber({super.key});

  @override
  State<LoginScreenCyber> createState() => _LoginScreenCyberState();
}

class _LoginScreenCyberState extends State<LoginScreenCyber>
    with TickerProviderStateMixin {
  late AnimationController _circuitController;
  late AnimationController _glowController;
  late AnimationController _soundwaveController;
  late AnimationController _taglineController;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();

  bool _showTokenModal = false;
  String _selectedTier = 'Delegate';

  @override
  void initState() {
    super.initState();
    _circuitController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();

    _glowController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _soundwaveController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    _taglineController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _circuitController.dispose();
    _glowController.dispose();
    _soundwaveController.dispose();
    _taglineController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _scanQRCode() async {
    try {
      String barcodeScanRes = await FlutterBarcodeScanner.scanBarcode(
        '#ff6666',
        'Cancel',
        true,
        ScanMode.QR,
      );
      if (barcodeScanRes != '-1' && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Scanned: $barcodeScanRes'),
            backgroundColor: const Color(0xFF00D4FF),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to scan QR code'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _handlePayment(String tier) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Processing payment for $tier tier...'),
          backgroundColor: const Color(0xFF00D4FF),
        ),
      );
    }
  }

  void _handleLogin() {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please fill in all fields'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login successful!'),
          backgroundColor: Color(0xFF00FF88),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated Background
          _buildAnimatedBackground(),

          // Main Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),

                  // Logo and Title
                  _buildHeader(),

                  const SizedBox(height: 40),

                  // Login Form
                  _buildLoginForm(),

                  const SizedBox(height: 30),

                  // QR Scanner Panel
                  _buildQRScannerPanel(),

                  const SizedBox(height: 30),

                  // Tier Selection Cards
                  _buildTierCards(),

                  const SizedBox(height: 30),

                  // Action Buttons
                  _buildActionButtons(),

                  const SizedBox(height: 40),

                  // Floating Tagline
                  _buildFloatingTagline(),
                ],
              ),
            ),
          ),

          // Token Entry Modal
          if (_showTokenModal) _buildTokenModal(),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: _circuitController,
      builder: (context, child) {
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF0A0A1E), // Deep indigo
                Color(0xFF1A1A3E),
                Color(0xFF16213E),
              ],
            ),
          ),
          child: CustomPaint(
            painter: CircuitPainter(_circuitController.value),
            size: Size.infinite,
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Animated Logo
        AnimatedBuilder(
          animation: _glowController,
          builder: (context, child) {
            return Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF00D4FF), Color(0xFF00FF88)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00D4FF).withOpacity(_glowController.value * 0.5),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.computer,
                size: 60,
                color: Colors.white,
              ),
            );
          },
        ),

        const SizedBox(height: 20),

        // Title
        Text(
          'DIGITAL NIGERIA 2025',
          style: GoogleFonts.orbitron(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF00D4FF),
            shadows: [
              Shadow(
                color: const Color(0xFF00D4FF).withOpacity(0.5),
                blurRadius: 10,
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Cyber Innovation Summit',
          style: GoogleFonts.exo(
            fontSize: 16,
            color: Colors.white70,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05),
          ],
        ),
        border: Border.all(
          color: const Color(0xFF00D4FF).withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00D4FF).withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          // Email Field with Soundwave
          _buildCyberInputField(
            controller: _emailController,
            label: 'EMAIL',
            icon: Icons.email,
            keyboardType: TextInputType.emailAddress,
          ),

          const SizedBox(height: 20),

          // Password Field with Soundwave
          _buildCyberInputField(
            controller: _passwordController,
            label: 'PASSWORD',
            icon: Icons.lock,
            obscureText: true,
          ),

          const SizedBox(height: 30),

          // Login Button
          Container(
            width: double.infinity,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: const LinearGradient(
                colors: [Color(0xFF00D4FF), Color(0xFF00FF88)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00D4FF).withOpacity(0.3),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _handleLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: Text(
                'ACCESS SYSTEM',
                style: GoogleFonts.orbitron(
                  fontSize: 16,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCyberInputField({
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
          label,
          style: GoogleFonts.exo(
            fontSize: 12,
            color: const Color(0xFF00D4FF),
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF00D4FF).withOpacity(0.5),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00D4FF).withOpacity(0.2),
                blurRadius: 8,
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            style: GoogleFonts.exo(
              color: Colors.white,
              fontSize: 16,
            ),
            decoration: InputDecoration(
              prefixIcon: Icon(
                icon,
                color: const Color(0xFF00D4FF),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
        ),
        // Soundwave Animation
        AnimatedBuilder(
          animation: _soundwaveController,
          builder: (context, child) {
            return Container(
              height: 20,
              margin: const EdgeInsets.only(top: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  20,
                  (index) => Container(
                    width: 2,
                    height: 4 + sin((_soundwaveController.value * 2 * pi) + index * 0.5) * 8,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00FF88).withOpacity(0.6),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildQRScannerPanel() {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Color.lerp(
                const Color(0xFF00D4FF),
                const Color(0xFF00FF88),
                _glowController.value,
              )!,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00D4FF).withOpacity(_glowController.value * 0.3),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            children: [
              const Icon(
                Icons.qr_code_scanner,
                size: 48,
                color: Color(0xFF00D4FF),
              ),
              const SizedBox(height: 12),
              Text(
                'SCAN BADGE QR',
                style: GoogleFonts.orbitron(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _scanQRCode,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  side: const BorderSide(color: Color(0xFF00D4FF), width: 1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                child: Text(
                  'ACTIVATE SCANNER',
                  style: GoogleFonts.exo(
                    color: const Color(0xFF00D4FF),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTierCards() {
    return Column(
      children: [
        Text(
          'SELECT ACCESS TIER',
          style: GoogleFonts.orbitron(
            fontSize: 16,
            color: const Color(0xFF00D4FF),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _buildTierCard(
                title: 'VISITOR',
                price: '₦25,000',
                color: const Color(0xFF00FF88),
                features: ['Basic Access', 'Networking', 'Exhibition'],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTierCard(
                title: 'DELEGATE',
                price: '₦50,000',
                color: const Color(0xFF00D4FF),
                features: ['VIP Access', 'Workshops', 'Premium Networking'],
                isPopular: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTierCard(
                title: 'VIP',
                price: '₦100,000',
                color: const Color(0xFFFFD700),
                features: ['Executive Access', 'Private Sessions', 'VIP Lounge'],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTierCard({
    required String title,
    required String price,
    required Color color,
    required List<String> features,
    bool isPopular = false,
  }) {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return GestureDetector(
          onTap: () => setState(() => _selectedTier = title),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [
                  color.withOpacity(0.1),
                  color.withOpacity(0.05),
                ],
              ),
              border: Border.all(
                color: _selectedTier == title
                    ? color.withOpacity(0.8)
                    : color.withOpacity(0.3),
                width: _selectedTier == title ? 2 : 1,
              ),
              boxShadow: _selectedTier == title
                  ? [
                      BoxShadow(
                        color: color.withOpacity(_glowController.value * 0.4),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              children: [
                if (isPopular)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'POPULAR',
                      style: GoogleFonts.exo(
                        fontSize: 10,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: GoogleFonts.orbitron(
                    fontSize: 14,
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  price,
                  style: GoogleFonts.exo(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                ...features.map((feature) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '• $feature',
                        style: GoogleFonts.exo(
                          fontSize: 10,
                          color: Colors.white70,
                        ),
                      ),
                    )),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Paystack Button
        AnimatedBuilder(
          animation: _glowController,
          builder: (context, child) {
            return Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                gradient: const LinearGradient(
                  colors: [Color(0xFF00D4FF), Color(0xFF00FF88)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00D4FF).withOpacity(_glowController.value * 0.5),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () => _handlePayment(_selectedTier),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: Text(
                  'PAY WITH PAYSTACK - $_selectedTier',
                  style: GoogleFonts.orbitron(
                    fontSize: 14,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 16),

        // Token Entry Button
        TextButton(
          onPressed: () => setState(() => _showTokenModal = true),
          child: Text(
            'ENTER ACCESS TOKEN',
            style: GoogleFonts.exo(
              color: const Color(0xFF00D4FF),
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingTagline() {
    return AnimatedBuilder(
      animation: _taglineController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, sin(_taglineController.value * 2 * pi) * 5),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF00D4FF).withOpacity(0.2),
                  const Color(0xFF00FF88).withOpacity(0.2),
                ],
              ),
              border: Border.all(
                color: const Color(0xFF00D4FF).withOpacity(0.5),
                width: 1,
              ),
            ),
            child: Text(
              'BUILDING AFRICA\'S DIGITAL FUTURE',
              style: GoogleFonts.orbitron(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.w500,
                letterSpacing: 1.2,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        );
      },
    );
  }

  Widget _buildTokenModal() {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Container(
        color: Colors.black.withOpacity(0.5),
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.1),
                  Colors.white.withOpacity(0.05),
                ],
              ),
              border: Border.all(
                color: const Color(0xFF00D4FF),
                width: 2,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Hexagonal Frame Design
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00D4FF), Color(0xFF00FF88)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00D4FF).withOpacity(0.5),
                        blurRadius: 20,
                      ),
                    ],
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
                  style: GoogleFonts.orbitron(
                    fontSize: 20,
                    color: const Color(0xFF00D4FF),
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                TextField(
                  controller: _tokenController,
                  style: GoogleFonts.exo(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter your access token',
                    hintStyle: GoogleFonts.exo(
                      color: Colors.white54,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFF00D4FF),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFF00D4FF),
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
                          style: GoogleFonts.exo(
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
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Token validated successfully!'),
                                backgroundColor: Color(0xFF00FF88),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00D4FF),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'VALIDATE',
                          style: GoogleFonts.exo(
                            color: Colors.black,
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

class CircuitPainter extends CustomPainter {
  final double animation;

  CircuitPainter(this.animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00D4FF).withOpacity(0.3)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final path = Path();

    // Draw animated circuit patterns
    for (int i = 0; i < 10; i++) {
      final x = size.width * (i / 10.0);
      final y = size.height * (0.1 + sin(animation * 2 * pi + i) * 0.8);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    // Add some nodes
    for (int i = 0; i < 20; i++) {
      final x = size.width * (i / 20.0);
      final y = size.height * (0.2 + cos(animation * 2 * pi + i * 2) * 0.6);

      canvas.drawCircle(
        Offset(x, y),
        2,
        Paint()..color = const Color(0xFF00FF88).withOpacity(0.5),
      );
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CircuitPainter oldDelegate) => true;
}
