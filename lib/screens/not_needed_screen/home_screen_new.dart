import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme/app_theme.dart';
import '../widgets/premium_components.dart';
import 'agenda_screen_new.dart';
import 'speakers_screen_new.dart';
import 'exhibition_screen.dart';
import 'live_feed_screen.dart';
import 'package:carousel_slider/carousel_slider.dart';

class HomeScreenNew extends StatefulWidget {
  const HomeScreenNew({Key? key}) : super(key: key);

  @override
  State<HomeScreenNew> createState() => _HomeScreenNewState();
}

class _HomeScreenNewState extends State<HomeScreenNew> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int _currentBannerIndex = 0;

  final List<Map<String, String>> _sponsors = [
    {'name': 'Shell', 'logo': 'assets/images/sponsors/Shell.png'},
    {'name': 'Total', 'logo': 'assets/images/sponsors/TotalEnergies.png'},
    {'name': 'ExxonMobil', 'logo': 'assets/images/sponsors/ExxonMobile.png'},
    {'name': 'NLOG', 'logo': 'assets/images/sponsors/NLOG.png'},
    {'name': 'iPPG', 'logo': 'assets/images/sponsors/iPPG.png'},
    {'name': 'NUPIC', 'logo': 'assets/images/sponsors/NUPIC.png'},
  ];

  final List<Map<String, dynamic>> _features = [
    {
      'title': 'Agenda',
      'subtitle': 'View schedule',
      'icon': Icons.calendar_today,
      'gradient': AppTheme.primaryGradient,
      'screen': const AgendaScreenNew(),
    },
    {
      'title': 'Speakers',
      'subtitle': 'Meet experts',
      'icon': Icons.mic,
      'gradient': AppTheme.accentGradient,
      'screen': const SpeakersScreenNew(),
    },
    {
      'title': 'Exhibition',
      'subtitle': 'Explore booths',
      'icon': Icons.store,
      'gradient': AppTheme.goldGradient,
      'screen': ExhibitionScreen(),
    },
    {
      'title': 'Live Feed',
      'subtitle': 'Watch now',
      'icon': Icons.live_tv,
      'gradient': LinearGradient(
        colors: [AppTheme.accentOrange, AppTheme.error],
      ),
      'screen': LiveFeedScreen(),
    },
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildHeroSection(),
          SliverToBoxAdapter(child: _buildEventInfo()),
          SliverToBoxAdapter(child: _buildFeatureGrid()),
          SliverToBoxAdapter(child: _buildSponsorsSection()),
          SliverToBoxAdapter(child: _buildQuickStats()),
          const SliverToBoxAdapter(child: SizedBox(height: AppTheme.space32)),
        ],
      ),
    );
  }

  Widget _buildHeroSection() {
    return SliverAppBar(
      expandedHeight: 320,
      pinned: false,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: [
            // Background Image with Parallax Effect
            Positioned.fill(
              child: Image.asset(
                'assets/images/background.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  decoration: BoxDecoration(gradient: AppTheme.primaryGradient),
                ),
              ),
            ),
            
            // Gradient Overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.primaryBlue.withOpacity(0.7),
                      AppTheme.primaryBlue.withOpacity(0.9),
                    ],
                  ),
                ),
              ),
            ),
            
            // Content
            Positioned(
              left: AppTheme.space20,
              right: AppTheme.space20,
              bottom: AppTheme.space32,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Event Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.space12,
                      vertical: AppTheme.space8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.accentGold,
                      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.verified, color: AppTheme.primaryBlue, size: 16),
                        const SizedBox(width: AppTheme.space4),
                        Text(
                        'OFFICIAL EVENT APP',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.secondaryBlue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: AppTheme.space16),
                  
                  // Event Title
                  Text(
                    'Nigeria International\nEnergy Summit',
                    style: AppTheme.h2.copyWith(
                      color: AppTheme.white,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  
                  const SizedBox(height: AppTheme.space12),
                  
                  // Event Details
                  Row(
                    children: [
                      _buildInfoPill(Icons.calendar_today, '24-27 Feb 2025'),
                      const SizedBox(width: AppTheme.space8),
                      _buildInfoPill(Icons.location_on, 'Abuja, Nigeria'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoPill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.space12,
        vertical: AppTheme.space8,
      ),
      decoration: BoxDecoration(
        color: AppTheme.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        border: Border.all(color: AppTheme.white.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppTheme.white, size: 14),
          const SizedBox(width: AppTheme.space4),
          Text(
            text,
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventInfo() {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.space20),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.space12),
                  decoration: BoxDecoration(
                    gradient: AppTheme.accentGradient,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                  ),
                  child: const Icon(Icons.info, color: AppTheme.white, size: 24),
                ),
                const SizedBox(width: AppTheme.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome to NIES 2025', style: AppTheme.h5),
                      Text(
                        'Powering Africa\'s Energy Future',
                        style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppTheme.space16),
            const Divider(color: AppTheme.lightGray),
            const SizedBox(height: AppTheme.space12),
            
            Text(
              'Join industry leaders, policymakers, and innovators for three days of transformative discussions on Nigeria\'s energy landscape.',
              style: AppTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.space20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Explore', style: AppTheme.h4),
          const SizedBox(height: AppTheme.space16),
          
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppTheme.space16,
              mainAxisSpacing: AppTheme.space16,
              childAspectRatio: 1.1,
            ),
            itemCount: _features.length,
            itemBuilder: (context, index) {
              return _buildFeatureCard(_features[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(Map<String, dynamic> feature) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => feature['screen']),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: feature['gradient'],
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          boxShadow: AppTheme.shadowMedium,
        ),
        child: Stack(
          children: [
            // Background Pattern
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                child: CustomPaint(
                  painter: _DotPatternPainter(),
                ),
              ),
            ),
            
            // Content
            Padding(
              padding: const EdgeInsets.all(AppTheme.space16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppTheme.space12),
                    decoration: BoxDecoration(
                      color: AppTheme.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                    ),
                    child: Icon(feature['icon'], color: AppTheme.white, size: 28),
                  ),
                  
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        feature['title'],
                        style: AppTheme.h5.copyWith(
                          color: AppTheme.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppTheme.space4),
                      Text(
                        feature['subtitle'],
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Arrow Icon
            Positioned(
              right: AppTheme.space12,
              top: AppTheme.space12,
              child: Icon(
                Icons.arrow_forward_ios,
                color: AppTheme.white.withOpacity(0.6),
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSponsorsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.space24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.space20),
            child: Text('Lead Sponsors', style: AppTheme.h4),
          ),
          
          const SizedBox(height: AppTheme.space16),
          
          CarouselSlider(
            options: CarouselOptions(
              height: 80,
              autoPlay: true,
              autoPlayInterval: const Duration(seconds: 3),
              enlargeCenterPage: true,
              viewportFraction: 0.3,
            ),
            items: _sponsors.map((sponsor) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: AppTheme.space8),
                padding: const EdgeInsets.all(AppTheme.space12),
                decoration: BoxDecoration(
                  color: AppTheme.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  boxShadow: AppTheme.shadowSmall,
                ),
                child: Image.asset(
                  sponsor['logo']!,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Center(
                    child: Text(
                      sponsor['name']!,
                      style: AppTheme.bodySmall.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.space20),
      child: Row(
        children: [
          Expanded(child: _buildStatCard('500+', 'Attendees', Icons.people)),
          const SizedBox(width: AppTheme.space12),
          Expanded(child: _buildStatCard('50+', 'Speakers', Icons.mic)),
          const SizedBox(width: AppTheme.space12),
          Expanded(child: _buildStatCard('30+', 'Exhibitors', Icons.store)),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon) {
    return PremiumCard(
      padding: const EdgeInsets.all(AppTheme.space16),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.secondaryGreen, size: 28),
          const SizedBox(height: AppTheme.space8),
          Text(
            value,
            style: AppTheme.h4.copyWith(color: AppTheme.secondaryBlue),
          ),
          Text(
            label,
            style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Custom painter for dot pattern background
class _DotPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    const spacing = 15.0;
    const dotRadius = 1.5;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
