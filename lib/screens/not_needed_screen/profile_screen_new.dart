import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui';
import '../theme/app_theme.dart';
import '../widgets/premium_components.dart';
import 'package:qr_flutter/qr_flutter.dart' if (dart.library.html) 'package:qr_flutter/qr_flutter.dart';

class ProfileScreenNew extends StatefulWidget {
  const ProfileScreenNew({Key? key}) : super(key: key);

  @override
  State<ProfileScreenNew> createState() => _ProfileScreenNewState();
}

class _ProfileScreenNewState extends State<ProfileScreenNew> {
  String _firstName = "Digital";
  String _lastName = "Nigeria";
  String _email = "user@digitalnigeria.com";
  String _phone = "+234 XXX XXX XXXX";
  String _organization = "Loading...";
  String _designation = "Attendee";
  String _userId = "DN2025-XXXX";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _firstName = prefs.getString('user_firstname') ?? "Digital";
      _lastName = prefs.getString('user_lastname') ?? "Nigeria";
      _email = prefs.getString('user_email') ?? "user@digitalnigeria.com";
      _phone = prefs.getString('user_phone') ?? "+234 XXX XXX XXXX";
      _organization = prefs.getString('user_organization') ?? "Digital Nigeria";
      _designation = prefs.getString('user_designation') ?? "Attendee";
      _userId = prefs.getString('user_id') ?? "DN2025-${DateTime.now().millisecondsSinceEpoch}";
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.primaryGreen),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.offWhite, AppTheme.white],
          ),
        ),
        child: CustomScrollView(
          slivers: [
            _buildHeader(),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.space20),
                child: Column(
                  children: [
                    _buildQRCodeSection(),
                    const SizedBox(height: AppTheme.space24),
                    _buildInfoSection(),
                    const SizedBox(height: AppTheme.space24),
                    _buildActionButtons(),
                    const SizedBox(height: AppTheme.space32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: [
            // Gradient Background
            Container(
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
              ),
            ),

            // Profile Avatar
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      shape: BoxShape.circle,
                      boxShadow: AppTheme.shadowLarge,
                    ),
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.primaryGreen.withOpacity(0.3),
                            AppTheme.secondaryBlue.withOpacity(0.3),
                          ],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 50,
                        color: AppTheme.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.space12),
                  Text(
                    "$_firstName $_lastName",
                    style: AppTheme.h3.copyWith(color: AppTheme.white),
                  ),
                  Text(
                    _designation,
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQRCodeSection() {
    return PremiumCard(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.space12),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                ),
                child: const Icon(Icons.qr_code, color: AppTheme.white),
              ),
              const SizedBox(width: AppTheme.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('My Badge QR Code', style: AppTheme.h5),
                    Text(
                      'Scan to share contact',
                      style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppTheme.space24),

          // QR Code
          Container(
            padding: const EdgeInsets.all(AppTheme.space16),
            decoration: BoxDecoration(
              color: AppTheme.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              border: Border.all(color: AppTheme.lightGray, width: 2),
            ),
            child: _buildQRCode(),
          ),

          const SizedBox(height: AppTheme.space16),

          Text(
            'Badge ID: $_userId',
            style: AppTheme.bodyMedium.copyWith(
              fontFamily: 'monospace',
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQRCode() {
    // For web, we'll show a placeholder. For mobile, QR code will work
    try {
      return QrImageView(
        data: _userId,
        version: QrVersions.auto,
        size: 200,
        backgroundColor: AppTheme.white,
      );
    } catch (e) {
      // Fallback for web or if QR package not available
      return Container(
        width: 200,
        height: 200,
        color: AppTheme.lightGray,
        child: const Center(
          child: Icon(Icons.qr_code, size: 100, color: AppTheme.mediumGray),
        ),
      );
    }
  }

  Widget _buildInfoSection() {
    return Column(
      children: [
        _buildInfoCard(
          icon: Icons.email,
          title: 'Email',
          value: _email,
          gradient: AppTheme.primaryGradient,
        ),
        const SizedBox(height: AppTheme.space12),
        _buildInfoCard(
          icon: Icons.phone,
          title: 'Phone',
          value: _phone,
          gradient: AppTheme.accentGradient,
        ),
        const SizedBox(height: AppTheme.space12),
        _buildInfoCard(
          icon: Icons.business,
          title: 'Organization',
          value: _organization,
          gradient: AppTheme.goldGradient,
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required LinearGradient gradient,
  }) {
    return PremiumCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.space12),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
            ),
            child: Icon(icon, color: AppTheme.white, size: 24),
          ),
          const SizedBox(width: AppTheme.space16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray),
                ),
                const SizedBox(height: AppTheme.space4),
                Text(
                  value,
                  style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        PremiumButton(
          text: 'Edit Profile',
          onPressed: () {
            // TODO: Implement edit profile
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Edit profile coming soon!')),
            );
          },
          icon: Icons.edit,
        ),
        const SizedBox(height: AppTheme.space12),
        PremiumButton(
          text: 'Share Contact',
          onPressed: () {
            // TODO: Implement share contact
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Share feature coming soon!')),
            );
          },
          icon: Icons.share,
          isOutlined: true,
        ),
      ],
    );
  }
}
