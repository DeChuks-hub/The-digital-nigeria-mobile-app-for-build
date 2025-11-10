import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import '../services/api_service.dart';
import '../utils/responsive.dart';
import '../utils/token_manager.dart';
import 'home_screen.dart';
import 'package:url_launcher/url_launcher.dart';

/// Digital Nigeria 2025 - Multi-Step Registration Screen
/// 
/// Features:
/// - Step 1: Create Account
/// - Step 2: Select Registration Tier (VIP, Delegate, Visitor)
/// - Step 3: Payment with Paystack
/// - Token-based registration option
/// 
/// Tiers:
/// - VIP: ₦500,000
/// - Delegate: ₦150,000
/// - Visitor: ₦10,000

class RegisterScreenBrand extends StatefulWidget {
  const RegisterScreenBrand({Key? key}) : super(key: key);

  @override
  State<RegisterScreenBrand> createState() => _RegisterScreenBrandState();
}

class _RegisterScreenBrandState extends State<RegisterScreenBrand> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();
  
  // Form controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _tokenController = TextEditingController();
  
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _hasToken = false;
  String? _selectedTier;
  
  // Brand Colors
  static const Color primaryGreen = Color(0xFF00A651);
  static const Color darkGreen = Color(0xFF006837);
  static const Color accentGold = Color(0xFDB913);
  static const Color navyBlue = Color(0xFF1A1F3A);
  static const Color lightGrey = Color(0xFFF5F5F5);
  static const Color darkGrey = Color(0xFF666666);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF2D2D2D);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 0) {
      if (_hasToken) {
        // Validate token and skip to payment
        if (_tokenController.text.isNotEmpty) {
          setState(() => _currentStep = 2);
        }
      } else if (_formKey.currentState!.validate()) {
        setState(() => _currentStep = 1);
      }
    } else if (_currentStep == 1) {
      if (_selectedTier != null) {
        setState(() => _currentStep = 2);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please select a registration tier',
              style: GoogleFonts.inter(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  Map<String, dynamic> _getTierDetails(String tier) {
    switch (tier) {
      case 'VIP':
        return {
          'name': 'VIP',
          'price': '₦500,000',
          'amount': 500000,
          'color': const Color(0xFFD4AF37), // Gold
          'icon': Icons.star,
          'benefits': [
            'Front-row seating at all sessions',
            'Exclusive VIP lounge access',
            'Private networking dinner',
            'Premium event materials',
            'Priority speaker meet & greet',
            'VIP certificate of attendance',
          ],
        };
      case 'Delegate':
        return {
          'name': 'Delegate',
          'price': '₦150,000',
          'amount': 150000,
          'color': primaryGreen,
          'icon': Icons.business_center,
          'benefits': [
            'Access to all conference sessions',
            'Networking opportunities',
            'Conference materials',
            'Certificate of attendance',
            'Exhibition hall access',
          ],
        };
      case 'Visitor':
        return {
          'name': 'Visitor',
          'price': '₦10,000',
          'amount': 10000,
          'color': navyBlue,
          'icon': Icons.person,
          'benefits': [
            'Access to selected sessions',
            'Exhibition hall access',
            'Basic conference materials',
            'Certificate of attendance',
          ],
        };
      default:
        return {};
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pureWhite,
      appBar: AppBar(
        backgroundColor: pureWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: navyBlue),
          onPressed: () {
            if (_currentStep > 0) {
              _previousStep();
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: Text(
          'Create Account',
          style: GoogleFonts.inter(
            color: navyBlue,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Progress Indicator
          _buildProgressIndicator(),
          
          // Content
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(24),
              child: _buildStepContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          _buildProgressDot(0, 'Account'),
          _buildProgressLine(0),
          _buildProgressDot(1, 'Tier'),
          _buildProgressLine(1),
          _buildProgressDot(2, 'Payment'),
        ],
      ),
    );
  }

  Widget _buildProgressDot(int step, String label) {
    final isActive = _currentStep >= step;
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isActive ? primaryGreen : lightGrey,
              shape: BoxShape.circle,
              border: Border.all(
                color: isActive ? primaryGreen : darkGrey.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Center(
              child: isActive
                  ? const Icon(Icons.check, color: pureWhite, size: 20)
                  : Text(
                      '${step + 1}',
                      style: GoogleFonts.inter(
                        color: darkGrey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: isActive ? primaryGreen : darkGrey,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressLine(int step) {
    final isActive = _currentStep > step;
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 30),
        color: isActive ? primaryGreen : lightGrey,
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildStep1CreateAccount();
      case 1:
        return _buildStep2SelectTier();
      case 2:
        return _buildStep3Payment();
      default:
        return const SizedBox();
    }
  }

  // STEP 1: Create Account
  Widget _buildStep1CreateAccount() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create Your Account',
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: navyBlue,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Join 10,000+ innovators at Digital Nigeria 2025',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: darkGrey,
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Token Option Toggle
          InkWell(
            onTap: () {
              setState(() => _hasToken = !_hasToken);
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _hasToken ? primaryGreen.withOpacity(0.1) : lightGrey,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _hasToken ? primaryGreen : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _hasToken ? Icons.check_circle : Icons.vpn_key_outlined,
                    color: _hasToken ? primaryGreen : darkGrey,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Have a registration token? Register here',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _hasToken ? primaryGreen : textDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          if (_hasToken) ...[
            // Token Input
            TextFormField(
              controller: _tokenController,
              style: GoogleFonts.inter(
                fontSize: 15,
                color: textDark,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                labelText: 'Registration Token',
                hintText: 'Enter your token code',
                prefixIcon: const Icon(Icons.vpn_key, color: primaryGreen),
                labelStyle: GoogleFonts.inter(color: darkGrey, fontWeight: FontWeight.w600),
                filled: true,
                fillColor: lightGrey,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: primaryGreen, width: 2),
                ),
              ),
              validator: (value) {
                if (_hasToken && (value == null || value.isEmpty)) {
                  return 'Please enter your token';
                }
                return null;
              },
            ),
          ] else ...[
            // Regular Registration Form
            TextFormField(
              controller: _nameController,
              style: GoogleFonts.inter(fontSize: 15, color: textDark, fontWeight: FontWeight.w500),
              decoration: _inputDecoration('Full Name', 'Enter your full name', Icons.person_outline),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your name';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 20),
            
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              style: GoogleFonts.inter(fontSize: 15, color: textDark, fontWeight: FontWeight.w500),
              decoration: _inputDecoration('Email Address', 'Enter your email', Icons.email_outlined),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your email';
                }
                if (!value.contains('@')) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 20),
            
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              style: GoogleFonts.inter(fontSize: 15, color: textDark, fontWeight: FontWeight.w500),
              decoration: _inputDecoration(
                'Create Password',
                'Minimum 8 characters',
                Icons.lock_outline,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    color: darkGrey,
                  ),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please create a password';
                }
                if (value.length < 8) {
                  return 'Password must be at least 8 characters';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 20),
            
            TextFormField(
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              style: GoogleFonts.inter(fontSize: 15, color: textDark, fontWeight: FontWeight.w500),
              decoration: _inputDecoration(
                'Confirm Password',
                'Re-enter your password',
                Icons.lock_outline,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirmPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    color: darkGrey,
                  ),
                  onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please confirm your password';
                }
                if (value != _passwordController.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
            ),
          ],
          
          const SizedBox(height: 32),
          
          // Next Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _nextStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: pureWhite,
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                shadowColor: primaryGreen.withOpacity(0.4),
              ),
              child: Text(
                _hasToken ? 'PROCEED TO PAYMENT' : 'NEXT: SELECT TIER',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Login Link
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Already have an account? ',
                  style: GoogleFonts.inter(fontSize: 14, color: darkGrey),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Login',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: primaryGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // STEP 2: Select Tier
  Widget _buildStep2SelectTier() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose Your Pass',
          style: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: navyBlue,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Select the registration tier that fits your needs',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: darkGrey,
          ),
        ),
        
        const SizedBox(height: 32),
        
        // Tier Cards
        _buildTierCard('VIP'),
        const SizedBox(height: 16),
        _buildTierCard('Delegate'),
        const SizedBox(height: 16),
        _buildTierCard('Visitor'),
        
        const SizedBox(height: 32),
        
        // Next Button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _nextStep,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGreen,
              foregroundColor: pureWhite,
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              shadowColor: primaryGreen.withOpacity(0.4),
            ),
            child: Text(
              'NEXT: PROCEED TO PAYMENT',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTierCard(String tier) {
    final details = _getTierDetails(tier);
    final isSelected = _selectedTier == tier;
    
    return InkWell(
      onTap: () => setState(() => _selectedTier = tier),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? details['color'].withOpacity(0.1) : pureWhite,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? details['color'] : lightGrey,
            width: isSelected ? 3 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: details['color'].withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: details['color'],
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    details['icon'],
                    color: pureWhite,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        details['name'],
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: navyBlue,
                        ),
                      ),
                      Text(
                        details['price'],
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: details['color'],
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: details['color'],
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, color: pureWhite, size: 20),
                  ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Benefits
            ...details['benefits'].map<Widget>((benefit) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: details['color'],
                      size: 18,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        benefit,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: textDark,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  // STEP 3: Payment
  Widget _buildStep3Payment() {
    final tierDetails = _selectedTier != null ? _getTierDetails(_selectedTier!) : null;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Complete Payment',
          style: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: navyBlue,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Secure payment powered by Paystack',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: darkGrey,
          ),
        ),
        
        const SizedBox(height: 32),
        
        // Order Summary
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: lightGrey,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: primaryGreen.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order Summary',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: navyBlue,
                ),
              ),
              const SizedBox(height: 20),
              
              if (tierDetails != null) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${tierDetails['name']} Pass',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: textDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      tierDetails['price'],
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: textDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Amount',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: navyBlue,
                      ),
                    ),
                    Text(
                      tierDetails['price'],
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: primaryGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        
        const SizedBox(height: 32),
        
        // Paystack Payment Button
        SizedBox(
          width: double.infinity,
          height: 64,
          child: ElevatedButton(
            onPressed: () async {
              try {
                // Show loading
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => Center(
                    child: CircularProgressIndicator(color: primaryGreen),
                  ),
                );

                // If using a token, register directly
                if (_hasToken && _tokenController.text.isNotEmpty) {
                  final registerResponse = await ApiService().register(
                    fullName: _nameController.text,
                    email: _emailController.text,
                    password: _passwordController.text,
                    tier: _selectedTier,
                    token: _tokenController.text,
                  );

                  Navigator.pop(context); // Close loading

                  if (registerResponse['success'] == true) {
                    // Save token and navigate to home
                    final token = registerResponse['data']['token'];
                    final userId = registerResponse['data']['user']['id'].toString();
                    await TokenManager.saveToken(token, userId);
                    
                    if (mounted) {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          title: Row(
                            children: [
                              const Icon(Icons.check_circle, color: primaryGreen, size: 32),
                              const SizedBox(width: 12),
                              Text('Success!', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                            ],
                          ),
                          content: Text(
                            'Registration successful! You can now access the app.',
                            style: GoogleFonts.inter(),
                          ),
                          actions: [
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(builder: (context) => HomeScreen()),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryGreen,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: Text('Continue', style: GoogleFonts.inter(color: pureWhite)),
                            ),
                          ],
                        ),
                      );
                    }
                  } else {
                    throw Exception(registerResponse['message'] ?? 'Registration failed');
                  }
                } else {
                  // PAYMENT-FIRST FLOW: Initialize payment WITHOUT creating user
                  final tierDetails = _getTierDetails(_selectedTier!);
                  final paymentData = {
                    'email': _emailController.text,
                    'full_name': _nameController.text,
                    'tier': _selectedTier,
                    'amount': tierDetails['amount'] * 100, // Convert to kobo (amount is already int)
                  };

                  print("\n🎯 === PAYMENT-FIRST FLOW ===");
                  print("📊 Payment data: $paymentData");
                  print("🔗 Endpoint: /registration/initialize-payment-only");

                  // Initialize payment WITHOUT creating user
                  final paymentResponse = await ApiService().post(
                    '/registration/initialize-payment-only',
                    paymentData,
                  );

                  print("🔍 Payment response: $paymentResponse");
                  Navigator.pop(context); // Close loading

                  if (paymentResponse['success'] == true) {
                    final authorizationUrl = paymentResponse['data']['authorization_url'];
                    final reference = paymentResponse['data']['reference'];

                    print("✅ Payment URL: $authorizationUrl");
                    print("✅ Reference: $reference");

                    if (authorizationUrl == null || authorizationUrl.isEmpty) {
                      throw Exception('No payment URL received');
                    }

                    // Launch payment URL immediately
                    print("🚀 Launching payment URL...");
                    final uri = Uri.parse(authorizationUrl);
                    
                    if (await canLaunchUrl(uri)) {
                      final launched = await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                      
                      if (launched) {
                        print("✅ Payment page opened successfully!");
                        
                        if (mounted) {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              title: Row(
                                children: [
                                  const Icon(Icons.payment, color: Color(0xFF00C3F7), size: 32),
                                  const SizedBox(width: 12),
                                  Text('Payment Opened', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                                ],
                              ),
                              content: Text(
                                'Complete payment in the browser. You\'ll be redirected to login after successful payment.',
                                style: GoogleFonts.inter(),
                              ),
                              actions: [
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(context); // Close dialog
                                    Navigator.pop(context); // Go back to login
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryGreen,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: Text('OK', style: GoogleFonts.inter(color: pureWhite)),
                                ),
                              ],
                            ),
                          );
                        }
                      } else {
                        throw Exception('Failed to launch payment URL');
                      }
                    } else {
                      throw Exception('Cannot launch URL: $authorizationUrl');
                    }
                  } else {
                    throw Exception(paymentResponse['message'] ?? 'Payment initialization failed');
                  }
                }
              } catch (e) {
                // Ensure loading is closed
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
                
                print("🚨 Registration/Payment error: $e");
                
                if (mounted) {
                  String errorMessage = e.toString();
                  // Clean up error message
                  if (errorMessage.startsWith('Exception: ')) {
                    errorMessage = errorMessage.replaceFirst('Exception: ', '');
                  }
                  
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      title: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red, size: 32),
                          const SizedBox(width: 12),
                          Text('Error', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                        ],
                      ),
                      content: Text(
                        errorMessage,
                        style: GoogleFonts.inter(),
                      ),
                      actions: [
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text('OK', style: GoogleFonts.inter(color: pureWhite)),
                        ),
                      ],
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00C3F7), // Paystack blue
              foregroundColor: pureWhite,
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.payment, size: 28),
                const SizedBox(width: 12),
                Text(
                  'PAY SECURELY WITH PAYSTACK',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Help Link
        Center(
          child: TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.help_outline, color: darkGrey),
            label: Text(
              'Need help? View Event Info',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: darkGrey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String label, String hint, IconData icon, {Widget? suffixIcon}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: primaryGreen, size: 22),
      suffixIcon: suffixIcon,
      labelStyle: GoogleFonts.inter(color: darkGrey, fontWeight: FontWeight.w600),
      hintStyle: GoogleFonts.inter(color: darkGrey.withOpacity(0.5), fontSize: 14),
      filled: true,
      fillColor: lightGrey,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: primaryGreen, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    );
  }
}
