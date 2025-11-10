import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme/app_theme.dart';
import '../widgets/premium_components.dart';
import 'register_screen_new.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';

class LoginScreenNew extends StatefulWidget {
  const LoginScreenNew({Key? key}) : super(key: key);

  @override
  State<LoginScreenNew> createState() => _LoginScreenNewState();
}

class _LoginScreenNewState extends State<LoginScreenNew> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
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
    super.dispose();
  }

  Future<void> _scanQRCode() async {
    setState(() => _isScanning = true);
    
    try {
      String scannedCode = await FlutterBarcodeScanner.scanBarcode(
        "#00D9A3",
        "Cancel",
        true,
        ScanMode.QR,
      );
      
      if (scannedCode != "-1") {
        // TODO: Implement QR login logic
        _showMessage("QR Code Scanned: $scannedCode", isSuccess: true);
      }
    } catch (e) {
      _showMessage("Failed to scan QR code", isSuccess: false);
    } finally {
      setState(() => _isScanning = false);
    }
  }

  void _showMessage(String message, {required bool isSuccess}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.error,
              color: AppTheme.white,
            ),
            const SizedBox(width: AppTheme.space12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isSuccess ? AppTheme.success : AppTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        ),
      ),
    );
  }

  void _navigateToRegister() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const RegisterScreenNew(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.primaryGreen,
              AppTheme.primaryGreen.withOpacity(0.8),
              AppTheme.secondaryBlue.withOpacity(0.3),
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.space24),
                child: Column(
                  children: [
                    const SizedBox(height: AppTheme.space48),
                    
                    // Logo & Title
                    _buildHeader(),
                    
                    const SizedBox(height: AppTheme.space64),
                    
                    // Main Action Cards
                    _buildActionCards(),
                    
                    const SizedBox(height: AppTheme.space32),
                    
                    // Footer
                    _buildFooter(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Logo Container
        Container(
          padding: const EdgeInsets.all(AppTheme.space20),
          decoration: BoxDecoration(
            color: AppTheme.white,
            shape: BoxShape.circle,
            boxShadow: AppTheme.shadowGlow,
          ),
          child: Image.asset(
            'assets/images/digitalnigeria.png',
            width: 80,
            height: 80,
            errorBuilder: (context, error, stackTrace) => const Icon(
              Icons.event,
              size: 80,
              color: AppTheme.primaryGreen,
            ),
          ),
        ),
        
        const SizedBox(height: AppTheme.space24),
        
        Text(
          'Digital Nigeria 2025',
          style: AppTheme.h2.copyWith(
            color: AppTheme.white,
            fontWeight: FontWeight.w800,
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: AppTheme.space8),
        
        Text(
          'Nigeria International Energy Summit',
          style: AppTheme.bodyLarge.copyWith(
            color: AppTheme.white.withOpacity(0.9),
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: AppTheme.space8),
        
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.space16,
            vertical: AppTheme.space8,
          ),
          decoration: BoxDecoration(
            color: AppTheme.accentGold,
            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          ),
          child: Text(
            '📍 24-27 February 2025 • Abuja',
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.secondaryBlue,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCards() {
    return Column(
      children: [
        // QR Code Login Card
        _buildGlassCard(
          icon: Icons.qr_code_scanner,
          title: 'Scan Badge to Login',
          subtitle: 'Quick access with your event QR code',
          gradient: AppTheme.accentGradient,
          onTap: _scanQRCode,
          isLoading: _isScanning,
        ),
        
        const SizedBox(height: AppTheme.space16),
        
        // Register Card
        _buildGlassCard(
          icon: Icons.how_to_reg,
          title: 'New Registration',
          subtitle: 'Join the summit - Register now',
          gradient: AppTheme.goldGradient,
          onTap: _navigateToRegister,
        ),
        
        const SizedBox(height: AppTheme.space16),
        
        // Info Card
        _buildInfoCard(),
      ],
    );
  }

  Widget _buildGlassCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required LinearGradient gradient,
    required VoidCallback onTap,
    bool isLoading = false,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
            border: Border.all(
              color: AppTheme.white.withOpacity(0.3),
              width: 1.5,
            ),
            boxShadow: AppTheme.shadowMedium,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isLoading ? null : onTap,
              borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.space24),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppTheme.space16),
                      decoration: BoxDecoration(
                        gradient: gradient,
                        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                        boxShadow: AppTheme.shadowSmall,
                      ),
                      child: Icon(icon, color: AppTheme.white, size: 32),
                    ),
                    
                    const SizedBox(width: AppTheme.space16),
                    
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: AppTheme.h5.copyWith(color: AppTheme.white),
                          ),
                          const SizedBox(height: AppTheme.space4),
                          Text(
                            subtitle,
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.white.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    if (isLoading)
                      const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: AppTheme.white,
                          strokeWidth: 2,
                        ),
                      )
                    else
                      Icon(
                        Icons.arrow_forward_ios,
                        color: AppTheme.white.withOpacity(0.8),
                        size: 20,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(AppTheme.space20),
          decoration: BoxDecoration(
            color: AppTheme.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(
              color: AppTheme.white.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppTheme.accentGold,
                size: 24,
              ),
              const SizedBox(width: AppTheme.space12),
              Expanded(
                child: Text(
                  'First time attendee? Register to access exclusive content and networking opportunities',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.white.withOpacity(0.9),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Text(
          'Powered by',
          style: AppTheme.bodySmall.copyWith(
            color: AppTheme.white.withOpacity(0.6),
          ),
        ),
        const SizedBox(height: AppTheme.space8),
        Text(
          'NITDA • Digital Nigeria',
          style: AppTheme.bodyMedium.copyWith(
            color: AppTheme.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppTheme.space24),
        Text(
          '© 2025 All Rights Reserved',
          style: AppTheme.bodySmall.copyWith(
            color: AppTheme.white.withOpacity(0.5),
          ),
        ),
      ],
    );
  }
}
