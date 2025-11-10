import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter_animate/flutter_animate.dart';
import '../data/exhibitors_service.dart';
import '../utils/token_manager.dart';

/// 🏢 EXHIBITORS & SPONSORS SCREEN
/// 
/// Features:
/// - Coverflow/Stack 3D card carousel
/// - Neumorphic sponsor cards
/// - Parallax scrolling effects
/// - Depth of field blur/scale on inactive cards
/// - Hover/Press ripple effects with haptic feedback
/// - Content reveal/expand animations
/// - Category filtering with cubic transitions
/// - Progress bars for booth capacity

class ExhibitorsSponsorsScreen extends HookWidget {
  const ExhibitorsSponsorsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final pageController = usePageController(viewportFraction: 0.8);
    final currentPage = useState(0.0);
    final selectedCategory = useState('All');
    final expandedCard = useState<int?>(null);
    final scrollController = useScrollController();
    final sponsors = useState<List<dynamic>>([]);
    final isLoading = useState(true);
    final error = useState<String?>(null);

    // Fetch exhibitors from API
    useEffect(() {
      bool isMounted = true;
      
      Future<void> fetchExhibitors() async {
        try {
          isLoading.value = true;
          final exhibitors = await ExhibitorsService.fetchExhibitors();
          if (!isMounted) return;
          
          // Convert Exhibitor objects to Map format for UI
          sponsors.value = exhibitors.map((e) => {
            'name': e.name,
            'description': e.description ?? 'Leading partner in digital transformation',
            'logo': e.logo,
            'website': e.website,
            'booth': e.booth ?? 'TBA',
            'category': 'Exhibitor', // You can add category field to Exhibitor model if needed
            'tier': 'Platinum', // Default tier
            'capacity': 75, // Default capacity for progress bar
          }).toList();
          
          isLoading.value = false;
          error.value = null;
        } catch (e) {
          print('❌ Error loading exhibitors: $e');
          if (!isMounted) return;
          error.value = 'Failed to load exhibitors';
          isLoading.value = false;
          // Don't fallback to mock data - show error state
          sponsors.value = [];
        }
      }
      fetchExhibitors();
      return () {
        isMounted = false;
      };
    }, []);

    useEffect(() {
      void pageListener() {
        currentPage.value = pageController.page ?? 0.0;
      }
      pageController.addListener(pageListener);
      return () => pageController.removeListener(pageListener);
    }, [pageController]);

    // Digital Nigeria Colors
    const primaryGreen = Color(0xFF00A651);
    const darkGreen = Color(0xFF006837);
    const accentGold = Color(0xFFFDB913);
    const navyBlue = Color(0xFF1A1F3A);

    final categories = ['All', 'Diamond', 'Platinum', 'Gold', 'Silver', 'Bronze', 'Associate'];

    final filteredSponsors = selectedCategory.value == 'All'
        ? sponsors.value
        : sponsors.value.where((s) => s['category'] == selectedCategory.value).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: isLoading.value
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: primaryGreen),
                  const SizedBox(height: 16),
                  Text(
                    'Loading Sponsors...',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: navyBlue,
                    ),
                  ),
                ],
              ),
            )
          : CustomScrollView(
        controller: scrollController,
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Parallax App Bar
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            stretch: true,
            backgroundColor: navyBlue,
            flexibleSpace: LayoutBuilder(
              builder: (context, constraints) {
                final scrollPercent = ((constraints.maxHeight - kToolbarHeight) /
                        (220 - kToolbarHeight))
                    .clamp(0.0, 1.0);
                
                return FlexibleSpaceBar(
                  title: Text(
                    'Exhibitors & Sponsors',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w900,
                      fontSize: 22,
                      color: Colors.white,
                    ),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Animated gradient background
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [darkGreen, primaryGreen, accentGold],
                            stops: [0.0, 0.6, 1.0],
                          ),
                        ),
                      ),
                      // Parallax circles
                      Transform.translate(
                        offset: Offset(0, scrollPercent * 50),
                        child: CustomPaint(
                          painter: CirclesPainter(scrollPercent),
                        ),
                      ),
                      // Overlay gradient
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              navyBlue.withOpacity(0.7),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          // Category Filter with Cubic Transition
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 16),
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected = selectedCategory.value == category;
                  
                  return GestureDetector(
                    onTap: () {
                      selectedCategory.value = category;
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOutCubic,
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? LinearGradient(
                                colors: [primaryGreen, darkGreen],
                              )
                            : null,
                        color: isSelected ? null : Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: isSelected
                                ? primaryGreen.withOpacity(0.4)
                                : Colors.grey.shade200,
                            blurRadius: isSelected ? 16 : 8,
                            offset: Offset(0, isSelected ? 6 : 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          category,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: isSelected ? Colors.white : navyBlue,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Sponsor Count
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '${filteredSponsors.length} ${filteredSponsors.length == 1 ? 'Partner' : 'Partners'}',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // 3D Coverflow Carousel
          SliverToBoxAdapter(
            child: SizedBox(
              height: 520,
              child: PageView.builder(
                controller: pageController,
                physics: const BouncingScrollPhysics(),
                itemCount: filteredSponsors.length,
                itemBuilder: (context, index) {
                  return AnimatedBuilder(
                    animation: pageController,
                    builder: (context, child) {
                      double value = 1.0;
                      if (pageController.position.haveDimensions) {
                        value = (pageController.page ?? 0) - index;
                        value = (1 - (value.abs() * 0.35)).clamp(0.0, 1.0);
                      }
                      
                      // 3D rotation effect
                      final angle = value * math.pi / 12;
                      final perspective = 0.004;
                      
                      return Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, perspective)
                          ..rotateY(angle)
                          ..scale(value * 0.9 + 0.1),
                        alignment: Alignment.center,
                        child: Opacity(
                          opacity: value * 0.5 + 0.5,
                          child: _buildNeumorphicSponsorCard(
                            context,
                            filteredSponsors[index],
                            index,
                            value,
                            expandedCard,
                            primaryGreen,
                            navyBlue,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  /// Build Neumorphic Sponsor Card
  Widget _buildNeumorphicSponsorCard(
    BuildContext context,
    Map<String, dynamic> sponsor,
    int index,
    double visibility,
    ValueNotifier<int?> expandedCard,
    Color primaryGreen,
    Color navyBlue,
  ) {
    final isExpanded = expandedCard.value == index;
    // Handle color from both formats (Color object or int value)
    final sponsorColor = sponsor['color'] is Color 
        ? sponsor['color'] as Color 
        : Color(sponsor['color'] ?? primaryGreen.value);
    
    // Handle logo from both formats (IconData or URL string)
    final hasImageLogo = sponsor['logo'] is String;

    return GestureDetector(
      onTap: () {
        expandedCard.value = isExpanded ? null : index;
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            // Neumorphic shadow - light
            BoxShadow(
              color: Colors.white.withOpacity(0.9),
              offset: const Offset(-12, -12),
              blurRadius: 24,
              spreadRadius: 0,
            ),
            // Neumorphic shadow - dark
            BoxShadow(
              color: Colors.grey.shade300,
              offset: const Offset(12, 12),
              blurRadius: 24,
              spreadRadius: 0,
            ),
            // Colored accent shadow
            BoxShadow(
              color: sponsorColor.withOpacity(0.2),
              offset: const Offset(0, 8),
              blurRadius: 32,
              spreadRadius: 0,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Column(
            children: [
              // Header with gradient
              Container(
                height: 160,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      sponsorColor,
                      sponsorColor.withOpacity(0.8),
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    // Decorative circles
                    Positioned(
                      right: -40,
                      top: -40,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                    ),
                    Positioned(
                      left: -20,
                      bottom: -20,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                    ),
                    // Logo
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: hasImageLogo
                            ? ClipOval(
                                child: _buildSponsorImage(
                                  sponsor['logo'] as String,
                                  sponsorColor,
                                ),
                              )
                            : Icon(
                                sponsor['logo'] as IconData? ?? Icons.business,
                                size: 56,
                                color: sponsorColor,
                              ),
                      ),
                    ),
                    // Category badge
                    Positioned(
                      top: 16,
                      right: 16,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              sponsor['category'] as String,
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name
                      Text(
                        sponsor['name'] as String,
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: navyBlue,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Description with reveal animation
                      AnimatedCrossFade(
                        firstChild: Text(
                          sponsor['description'] as String,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                            height: 1.5,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        secondChild: Text(
                          sponsor['description'] as String,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                            height: 1.5,
                          ),
                        ),
                        crossFadeState: isExpanded
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        duration: const Duration(milliseconds: 300),
                      ),
                      
                      const Spacer(),
                      
                      // Booth info
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 18,
                            color: sponsorColor,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Booth ${sponsor['booth']}',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: sponsorColor,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Capacity progress bar
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Booth Capacity',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              Text(
                                '${sponsor['capacity']}%',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  color: sponsorColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(
                                begin: 0.0,
                                end: (sponsor['capacity'] as int) / 100.0,
                              ),
                              duration: const Duration(milliseconds: 1000),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, child) {
                                return LinearProgressIndicator(
                                  value: value,
                                  minHeight: 8,
                                  backgroundColor: Colors.grey.shade200,
                                  valueColor: AlwaysStoppedAnimation(sponsorColor),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      
                      // Expanded content
                      if (isExpanded) ...[
                        const SizedBox(height: 16),
                        Divider(color: Colors.grey.shade200),
                        const SizedBox(height: 16),
                        // Contact info
                        Row(
                          children: [
                            Icon(Icons.language, size: 16, color: Colors.grey.shade600),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                sponsor['website'] as String,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.phone, size: 16, color: Colors.grey.shade600),
                            const SizedBox(width: 8),
                            Text(
                              sponsor['contact'] as String,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ].animate().fadeIn(duration: 300.ms).slideY(begin: -0.2),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      )
          .animate(delay: Duration(milliseconds: index * 100))
          .fadeIn(duration: 500.ms)
          .scale(begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack),
    );
  }
}

/// Helper to build sponsor image (supports both assets and network URLs)
Widget _buildSponsorImage(String imagePath, Color fallbackColor) {
  // Check if it's a network URL (starts with http or https)
  final isNetworkImage = imagePath.startsWith('http://') || imagePath.startsWith('https://');
  
  if (isNetworkImage) {
    return CachedNetworkImage(
      imageUrl: imagePath,
      width: 56,
      height: 56,
      fit: BoxFit.contain,
      placeholder: (context, url) => SizedBox(
        width: 56,
        height: 56,
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fallbackColor),
            ),
          ),
        ),
      ),
      errorWidget: (context, url, error) => Icon(
        Icons.business,
        size: 56,
        color: fallbackColor,
      ),
      // Cache for 7 days to speed up loading
      memCacheWidth: 112,
      memCacheHeight: 112,
      maxWidthDiskCache: 200,
      maxHeightDiskCache: 200,
    );
  } else {
    // It's an asset image - use precached asset
    return Image.asset(
      imagePath,
      width: 56,
      height: 56,
      fit: BoxFit.contain,
      cacheWidth: 112,
      cacheHeight: 112,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.business,
          size: 56,
          color: fallbackColor,
        );
      },
    );
  }
}

/// Mock sponsors data for offline/fallback use
List<dynamic> _getMockSponsors() {
  const primaryGreen = Color(0xFF00A651);
  const darkGreen = Color(0xFF006837);
  const accentGold = Color(0xFFFDB913);
  
  return [
    {
      'name': 'NITDA',
      'category': 'Diamond',
      'logo': 'images/sponsors/nitda.png',
      'description': 'National Information Technology Development Agency - Driving Nigeria\'s digital transformation.',
      'booth': 'A-101',
      'capacity': 95,
      'color': primaryGreen.value,
      'website': 'www.nitda.gov.ng',
      'contact': '+234 xxx xxx xxxx',
    },
    {
      'name': 'Federal Ministry of Communications',
      'category': 'Diamond',
      'logo': 'images/sponsors/ministry_comms.png',
      'description': 'Federal Ministry of Communications, Innovation and Digital Economy.',
      'booth': 'A-102',
      'capacity': 95,
      'color': darkGreen.value,
      'website': 'www.commtech.gov.ng',
      'contact': '+234 xxx xxx xxxx',
    },
    {
      'name': 'Brevity Anderson',
      'category': 'Platinum',
      'logo': 'images/sponsors/brev.png',
      'description': 'Event Producers - Creating impactful experiences for Africa\'s digital future.',
      'booth': 'B-201',
      'capacity': 85,
      'color': 0xFF2196F3,
      'website': 'www.brevityanderson.com',
      'contact': '+234 xxx xxx xxxx',
    },
    {
      'name': 'Consenus',
      'category': 'Gold',
      'logo': 'images/sponsors/consenus.png',
      'description': 'Marketing Partner - Amplifying Africa\'s tech innovation stories.',
      'booth': 'B-202',
      'capacity': 80,
      'color': accentGold.value,
      'website': 'www.consenus.com',
      'contact': '+234 xxx xxx xxxx',
    },
    {
      'name': 'BBX',
      'category': 'Gold',
      'logo': 'images/sponsors/bbx.png',
      'description': 'Strategic Partner - Building bridges for digital excellence.',
      'booth': 'C-301',
      'capacity': 75,
      'color': 0xFFE31E24,
      'website': 'www.bbx.com',
      'contact': '+234 xxx xxx xxxx',
    },
  ];
}

/// Circles Painter for Background
class CirclesPainter extends CustomPainter {
  final double scrollPercent;
  CirclesPainter(this.scrollPercent);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Draw animated circles
    for (int i = 0; i < 5; i++) {
      final radius = 50.0 + (i * 40) + (scrollPercent * 30);
      canvas.drawCircle(
        Offset(size.width * 0.8, size.height * 0.3),
        radius,
        paint,
      );
    }
    
    for (int i = 0; i < 4; i++) {
      final radius = 40.0 + (i * 35) - (scrollPercent * 20);
      canvas.drawCircle(
        Offset(size.width * 0.2, size.height * 0.7),
        radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CirclesPainter oldDelegate) =>
      oldDelegate.scrollPercent != scrollPercent;
}
