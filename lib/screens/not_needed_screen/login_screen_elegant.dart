import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import '../theme/app_theme.dart';
import '../utils/auth_helper.dart';
import 'register_screen_new.dart';

/// 🎨 Elegant & Professional Login Screen
/// Inspired by premium corporate design - Digital Nigeria 2025
class LoginScreenElegant extends StatefulWidget {
  const LoginScreenElegant({super.key});

  @override
  State<LoginScreenElegant> createState() => _LoginScreenElegantState();
}

class _LoginScreenElegantState extends State<LoginScreenElegant> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _rememberMe = false;
  
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));
    
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final result = await AuthHelper.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      if (result['success']) {
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        _showErrorSnackBar(result['message'] ?? 'Login failed');
      }
    } catch (e) {
      _showErrorSnackBar('An error occurred. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _scanQRCode() async {
    try {
      String barcode = await FlutterBarcodeScanner.scanBarcode(
        '#00B140',
        'Cancel',
        true,
        ScanMode.QR,
      );

      if (barcode != '-1' && mounted) {
        setState(() => _isLoading = true);
        final result = await AuthHelper.loginWithQR(barcode);
        
        if (!mounted) return;
        
        if (result['success']) {
          Navigator.pushReplacementNamed(context, '/home');
        } else {
          _showErrorSnackBar(result['message'] ?? 'QR login failed');
        }
        setState(() => _isLoading = false);
      }
    } catch (e) {
      _showErrorSnackBar('QR scan failed');
      setState(() => _isLoading = false);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWeb = size.width > 800;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.darkGreenGradient,
        ),
        child: Stack(
          children: [
            // Elegant geometric pattern overlay
            _buildGeometricPattern(),
            
            // Main content
            SafeArea(
              child: isWeb ? _buildWebLayout() : _buildMobileLayout(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGeometricPattern() {
    return Positioned.fill(
      child: CustomPaint(
        painter: _GeometricPatternPainter(),
      ),
    );
  }

  Widget _buildWebLayout() {
    return Row(
      children: [
        // Left side - Branding
        Expanded(
          flex: 5,
          child: _buildBrandingSection(),
        ),
        
        // Right side - Login form
        Expanded(
          flex: 4,
          child: Container(
            color: AppTheme.white,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.space64),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 450),
                  child: _buildLoginForm(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.1),
          
          // Logo section
          FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.space24),
                  decoration: BoxDecoration(
                    color: AppTheme.white.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.white.withOpacity(0.3), width: 2),
                  ),
                  child: const Icon(
                    Icons.computer,
                    size: 64,
                    color: AppTheme.white,
                  ),
                ),
                const SizedBox(height: AppTheme.space24),
                const Text(
                  'Digital Nigeria',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.white,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: AppTheme.space8),
                Text(
                  'Conference 2025',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.white.withOpacity(0.9),
                    letterSpacing: 2,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: AppTheme.space48),
          
          // Form card
          SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Container(
                margin: const EdgeInsets.all(AppTheme.space24),
                padding: const EdgeInsets.all(AppTheme.space32),
                decoration: BoxDecoration(
                  color: AppTheme.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: _buildLoginForm(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandingSection() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space64),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.space20),
                  decoration: BoxDecoration(
                    color: AppTheme.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                    border: Border.all(color: AppTheme.white.withOpacity(0.3), width: 2),
                  ),
                  child: const Icon(
                    Icons.computer,
                    size: 48,
                    color: AppTheme.white,
                  ),
                ),
                const SizedBox(height: AppTheme.space32),
                const Text(
                  'Welcome to',
                  style: TextStyle(
                    fontSize: 24,
                    color: AppTheme.white,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: AppTheme.space8),
                const Text(
                  'Digital Nigeria\nConference 2025',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.white,
                    height: 1.2,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: AppTheme.space24),
                Container(
                  height: 4,
                  width: 80,
                  decoration: BoxDecoration(
                    gradient: AppTheme.goldGradient,
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  ),
                ),
                const SizedBox(height: AppTheme.space32),
                Text(
                  'November 11-13, 2025\nBAT ICC, Abuja, Nigeria',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppTheme.white.withOpacity(0.9),
                    height: 1.6,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: AppTheme.space48),
                _buildFeatureItem(Icons.event, 'Access your personalized agenda'),
                const SizedBox(height: AppTheme.space16),
                _buildFeatureItem(Icons.people, 'Network with industry leaders'),
                const SizedBox(height: AppTheme.space16),
                _buildFeatureItem(Icons.badge, 'Digital event badge & QR code'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(AppTheme.space8),
          decoration: BoxDecoration(
            color: AppTheme.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
          ),
          child: Icon(icon, color: AppTheme.accentGold, size: 20),
        ),
        const SizedBox(width: AppTheme.space12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.white.withOpacity(0.9),
              letterSpacing: 0.3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Sign In',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkGreen,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: AppTheme.space8),
          Text(
            'Enter your credentials to access your account',
            style: TextStyle(
              fontSize: 15,
              color: AppTheme.mediumGray,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: AppTheme.space40),
          
          // Email field
          _buildTextField(
            controller: _emailController,
            label: 'Email Address',
            hint: 'your.email@example.com',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) return 'Email is required';
              if (!value.contains('@')) return 'Enter a valid email';
              return null;
            },
          ),
          
          const SizedBox(height: AppTheme.space24),
          
          // Password field
          _buildTextField(
            controller: _passwordController,
            label: 'Password',
            hint: 'Enter your password',
            icon: Icons.lock_outlined,
            obscureText: _obscurePassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                color: AppTheme.mediumGray,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Password is required';
              if (value.length < 6) return 'Password must be at least 6 characters';
              return null;
            },
          ),
          
          const SizedBox(height: AppTheme.space16),
          
          // Remember me & Forgot password
          Row(
            children: [
              InkWell(
                onTap: () => setState(() => _rememberMe = !_rememberMe),
                child: Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: _rememberMe ? AppTheme.primaryGreen : Colors.transparent,
                        border: Border.all(
                          color: _rememberMe ? AppTheme.primaryGreen : AppTheme.mediumGray,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: _rememberMe
                          ? const Icon(Icons.check, size: 14, color: AppTheme.white)
                          : null,
                    ),
                    const SizedBox(width: AppTheme.space8),
                    const Text(
                      'Remember me',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.darkGray,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  // TODO: Implement forgot password
                },
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppTheme.space32),
          
          // Login button
          SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.darkGreen,
                foregroundColor: AppTheme.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                ),
                elevation: 0,
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: AppTheme.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Sign In',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
            ),
          ),
          
          const SizedBox(height: AppTheme.space24),
          
          // Divider
          Row(
            children: [
              Expanded(child: Divider(color: AppTheme.lightGray)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.space16),
                child: Text(
                  'OR',
                  style: TextStyle(
                    color: AppTheme.mediumGray,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Expanded(child: Divider(color: AppTheme.lightGray)),
            ],
          ),
          
          const SizedBox(height: AppTheme.space24),
          
          // QR Scan button
          OutlinedButton.icon(
            onPressed: _isLoading ? null : _scanQRCode,
            icon: const Icon(Icons.qr_code_scanner, size: 20),
            label: const Text(
              'Scan QR Badge',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.darkGreen,
              side: const BorderSide(color: AppTheme.darkGreen, width: 2),
              padding: const EdgeInsets.symmetric(vertical: AppTheme.space16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              ),
            ),
          ),
          
          const SizedBox(height: AppTheme.space32),
          
          // Register link
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Don't have an account? ",
                style: TextStyle(
                  fontSize: 15,
                  color: AppTheme.mediumGray,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RegisterScreenNew()),
                  );
                },
                child: const Text(
                  'Register Now',
                  style: TextStyle(
                    fontSize: 15,
                    color: AppTheme.primaryGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppTheme.darkGreen,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: AppTheme.space8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: AppTheme.mediumGray.withOpacity(0.6)),
            prefixIcon: Icon(icon, color: AppTheme.darkGreen, size: 22),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: AppTheme.offWhite,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              borderSide: BorderSide(color: AppTheme.lightGray, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              borderSide: const BorderSide(color: AppTheme.darkGreen, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              borderSide: const BorderSide(color: AppTheme.error, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              borderSide: const BorderSide(color: AppTheme.error, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppTheme.space16,
              vertical: AppTheme.space16,
            ),
          ),
        ),
      ],
    );
  }
}

/// Elegant geometric pattern painter
class _GeometricPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Draw diagonal lines
    for (double i = -size.height; i < size.width + size.height; i += 40) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i + size.height, size.height),
        paint,
      );
    }

    // Draw circles
    final circlePaint = Paint()
      ..color = Colors.white.withOpacity(0.02)
      ..style = PaintingStyle.fill;

    for (double x = 0; x < size.width; x += 150) {
      for (double y = 0; y < size.height; y += 150) {
        canvas.drawCircle(Offset(x, y), 50, circlePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
