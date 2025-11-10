import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme/app_theme.dart';
import '../widgets/premium_components.dart';

class RegisterScreenNew extends StatefulWidget {
  const RegisterScreenNew({Key? key}) : super(key: key);

  @override
  State<RegisterScreenNew> createState() => _RegisterScreenNewState();
}

class _RegisterScreenNewState extends State<RegisterScreenNew> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  
  // Form Controllers
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _organizationController = TextEditingController();
  final TextEditingController _designationController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();
  
  String? _selectedCategory;
  String? _selectedGender;
  String? _selectedTitle;
  bool _hasToken = false;
  bool _agreedToTerms = false;
  bool _isSubmitting = false;

  final List<Map<String, dynamic>> _categories = [
    {
      'name': 'VIP Pass',
      'price': 500000.0,
      'color': AppTheme.accentGold,
      'icon': Icons.star,
      'features': [
        'Airport pick-up/drop-off',
        'Hotel accommodation',
        'VIP Lounge access',
        'All delegate benefits',
      ],
    },
    {
      'name': 'Delegate Pass',
      'price': 150000.0,
      'color': AppTheme.primaryGreen,
      'icon': Icons.badge,
      'features': [
        'Conference bag',
        'Lunch & coffee breaks',
        'All sessions access',
        'Networking events',
      ],
    },
    {
      'name': 'Visitor Pass',
      'price': 10000.0,
      'color': AppTheme.secondaryBlue,
      'icon': Icons.people,
      'features': [
        'Plenaries access',
        'Exhibition access',
        'Closing dinner',
        'Digital materials',
      ],
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _organizationController.dispose();
    _designationController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
      _pageController.animateToPage(
        _currentStep,
        duration: AppAnimations.normal,
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.animateToPage(
        _currentStep,
        duration: AppAnimations.normal,
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _submitRegistration() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreedToTerms) {
      _showMessage("Please agree to the terms and conditions", isSuccess: false);
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // TODO: Implement actual registration API call
      await Future.delayed(const Duration(seconds: 2)); // Simulated API call
      
      _showMessage("Registration successful!", isSuccess: true);
      
      // Navigate to payment or home
      Navigator.of(context).pop();
    } catch (e) {
      _showMessage("Registration failed. Please try again.", isSuccess: false);
    } finally {
      setState(() => _isSubmitting = false);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.offWhite, AppTheme.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildProgressIndicator(),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildCategorySelection(),
                    _buildPersonalInfo(),
                    _buildReviewAndSubmit(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space20),
      decoration: BoxDecoration(
        color: AppTheme.white,
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: AppTheme.primaryGreen),
            onPressed: _currentStep > 0 ? _previousStep : () => Navigator.pop(context),
          ),
          const SizedBox(width: AppTheme.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Registration', style: AppTheme.h4),
                Text(
                  'Step ${_currentStep + 1} of 3',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.space20),
      child: Row(
        children: List.generate(3, (index) {
          return Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: index < 2 ? AppTheme.space8 : 0),
              decoration: BoxDecoration(
                color: index <= _currentStep ? AppTheme.primaryGreen : AppTheme.lightGray,
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCategorySelection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.space20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Select Your Pass', style: AppTheme.h3),
          const SizedBox(height: AppTheme.space8),
          Text(
            'Choose the pass that best fits your needs',
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.mediumGray),
          ),
          
          const SizedBox(height: AppTheme.space24),
          
          // Token option
          PremiumCard(
            onTap: () {
              setState(() => _hasToken = !_hasToken);
            },
            color: _hasToken ? AppTheme.primaryGreen.withOpacity(0.1) : AppTheme.white,
            child: Row(
              children: [
                Icon(
                  _hasToken ? Icons.check_circle : Icons.circle_outlined,
                  color: _hasToken ? AppTheme.primaryGreen : AppTheme.mediumGray,
                ),
                const SizedBox(width: AppTheme.space12),
                Expanded(
                  child: Text(
                    'I have a registration token',
                    style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          
          if (_hasToken) ...[
            const SizedBox(height: AppTheme.space16),
            PremiumTextField(
              label: 'Registration Token',
              hint: 'Enter your token code',
              controller: _tokenController,
              prefixIcon: Icons.vpn_key,
            ),
          ],
          
          const SizedBox(height: AppTheme.space24),
          
          // Category cards
          ...List.generate(_categories.length, (index) {
            final category = _categories[index];
            final isSelected = _selectedCategory == category['name'];
            
            return Padding(
              padding: const EdgeInsets.only(bottom: AppTheme.space16),
              child: _buildCategoryCard(category, isSelected),
            );
          }),
          
          const SizedBox(height: AppTheme.space24),
          
          PremiumButton(
            text: 'Continue',
            onPressed: _selectedCategory != null || _hasToken ? _nextStep : () {},
            icon: Icons.arrow_forward,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(Map<String, dynamic> category, bool isSelected) {
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = category['name']),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(
            color: isSelected ? category['color'] : AppTheme.lightGray,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? AppTheme.shadowMedium : AppTheme.shadowSmall,
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(AppTheme.space16),
              decoration: BoxDecoration(
                color: category['color'].withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppTheme.radiusMedium),
                  topRight: Radius.circular(AppTheme.radiusMedium),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppTheme.space12),
                    decoration: BoxDecoration(
                      color: category['color'],
                      borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                    ),
                    child: Icon(category['icon'], color: AppTheme.white, size: 24),
                  ),
                  const SizedBox(width: AppTheme.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(category['name'], style: AppTheme.h5),
                        Text(
                          '₦${(category['price'] as double).toStringAsFixed(0)}',
                          style: AppTheme.bodyLarge.copyWith(
                            color: category['color'],
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isSelected ? Icons.check_circle : Icons.circle_outlined,
                    color: isSelected ? category['color'] : AppTheme.mediumGray,
                  ),
                ],
              ),
            ),
            
            // Features
            Padding(
              padding: const EdgeInsets.all(AppTheme.space16),
              child: Column(
                children: List.generate(
                  (category['features'] as List<String>).length,
                  (index) => Padding(
                    padding: const EdgeInsets.only(bottom: AppTheme.space8),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: AppTheme.primaryGreen,
                          size: 16,
                        ),
                        const SizedBox(width: AppTheme.space8),
                        Expanded(
                          child: Text(
                            category['features'][index],
                            style: AppTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfo() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.space20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Personal Information', style: AppTheme.h3),
            const SizedBox(height: AppTheme.space24),
            
            // Name fields
            Row(
              children: [
                Expanded(
                  child: PremiumTextField(
                    label: 'First Name',
                    hint: 'Enter first name',
                    controller: _firstNameController,
                    prefixIcon: Icons.person,
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: AppTheme.space12),
                Expanded(
                  child: PremiumTextField(
                    label: 'Last Name',
                    hint: 'Enter last name',
                    controller: _lastNameController,
                    prefixIcon: Icons.person,
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppTheme.space16),
            
            PremiumTextField(
              label: 'Email Address',
              hint: 'your.email@example.com',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.email,
              validator: (value) {
                if (value?.isEmpty ?? true) return 'Required';
                if (!value!.contains('@')) return 'Invalid email';
                return null;
              },
            ),
            
            const SizedBox(height: AppTheme.space16),
            
            PremiumTextField(
              label: 'Phone Number',
              hint: '+234 XXX XXX XXXX',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              prefixIcon: Icons.phone,
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
            ),
            
            const SizedBox(height: AppTheme.space16),
            
            PremiumTextField(
              label: 'Organization',
              hint: 'Company or institution',
              controller: _organizationController,
              prefixIcon: Icons.business,
            ),
            
            const SizedBox(height: AppTheme.space16),
            
            PremiumTextField(
              label: 'Designation',
              hint: 'Your job title',
              controller: _designationController,
              prefixIcon: Icons.work,
            ),
            
            const SizedBox(height: AppTheme.space32),
            
            Row(
              children: [
                Expanded(
                  child: PremiumButton(
                    text: 'Back',
                    onPressed: _previousStep,
                    isOutlined: true,
                  ),
                ),
                const SizedBox(width: AppTheme.space12),
                Expanded(
                  flex: 2,
                  child: PremiumButton(
                    text: 'Continue',
                    onPressed: _nextStep,
                    icon: Icons.arrow_forward,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewAndSubmit() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.space20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Review & Submit', style: AppTheme.h3),
          const SizedBox(height: AppTheme.space24),
          
          // Summary card
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildReviewItem('Pass Type', _selectedCategory ?? 'Token Registration'),
                _buildReviewItem('Name', '${_firstNameController.text} ${_lastNameController.text}'),
                _buildReviewItem('Email', _emailController.text),
                _buildReviewItem('Phone', _phoneController.text),
                if (_organizationController.text.isNotEmpty)
                  _buildReviewItem('Organization', _organizationController.text),
                if (_designationController.text.isNotEmpty)
                  _buildReviewItem('Designation', _designationController.text),
              ],
            ),
          ),
          
          const SizedBox(height: AppTheme.space24),
          
          // Terms and conditions
          GestureDetector(
            onTap: () => setState(() => _agreedToTerms = !_agreedToTerms),
            child: Row(
              children: [
                Icon(
                  _agreedToTerms ? Icons.check_box : Icons.check_box_outline_blank,
                  color: _agreedToTerms ? AppTheme.primaryGreen : AppTheme.mediumGray,
                ),
                const SizedBox(width: AppTheme.space12),
                Expanded(
                  child: Text(
                    'I agree to the Terms & Conditions and Privacy Policy',
                    style: AppTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: AppTheme.space32),
          
          PremiumButton(
            text: _hasToken ? 'Complete Registration' : 'Proceed to Payment',
            onPressed: _submitRegistration,
            isLoading: _isSubmitting,
            icon: Icons.check_circle,
          ),
          
          const SizedBox(height: AppTheme.space12),
          
          PremiumButton(
            text: 'Back',
            onPressed: _previousStep,
            isOutlined: true,
          ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.space12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray),
          ),
          const SizedBox(height: AppTheme.space4),
          Text(value, style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
