import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter_animate/flutter_animate.dart';

/// 🗺️ VENUE MAP SCREEN
/// 
/// Features:
/// - Interactive map with depth of field blur/scale
/// - Coverflow/Stack view for different venue floors
/// - Wormhole/Cubic transition between floors
/// - Hover/Press ripple effects on locations
/// - Parallax carousel for venue highlights
/// - Neumorphic location cards
/// - Progress indicators for navigation

class VenueMapScreen extends HookWidget {
  const VenueMapScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currentFloor = useState(0);
    final selectedLocation = useState<int?>(null);
    final pageController = usePageController(initialPage: 0, viewportFraction: 0.85);
    final scaleController = useAnimationController(
      duration: const Duration(milliseconds: 600),
    );
    final wormholeController = useAnimationController(
      duration: const Duration(milliseconds: 800),
    );

    // Digital Nigeria Colors
    const primaryGreen = Color(0xFF00A651);
    const darkGreen = Color(0xFF006837);
    const accentGold = Color(0xFFFDB913);
    const navyBlue = Color(0xFF1A1F3A);

    final floors = [
      {
        'name': 'Ground Floor',
        'description': 'Main Entrance & Registration',
        'locations': [
          {'name': 'Main Entrance', 'type': 'entrance', 'capacity': 500, 'x': 0.5, 'y': 0.8},
          {'name': 'Registration Desk', 'type': 'desk', 'capacity': 50, 'x': 0.3, 'y': 0.6},
          {'name': 'Information Center', 'type': 'info', 'capacity': 30, 'x': 0.7, 'y': 0.6},
          {'name': 'Main Lobby', 'type': 'lobby', 'capacity': 200, 'x': 0.5, 'y': 0.4},
        ],
      },
      {
        'name': 'First Floor',
        'description': 'Conference Halls & Workshops',
        'locations': [
          {'name': 'Main Hall A', 'type': 'hall', 'capacity': 1000, 'x': 0.3, 'y': 0.5},
          {'name': 'Main Hall B', 'type': 'hall', 'capacity': 800, 'x': 0.7, 'y': 0.5},
          {'name': 'Workshop Room 1', 'type': 'workshop', 'capacity': 100, 'x': 0.2, 'y': 0.7},
          {'name': 'Workshop Room 2', 'type': 'workshop', 'capacity': 100, 'x': 0.8, 'y': 0.7},
          {'name': 'VIP Lounge', 'type': 'lounge', 'capacity': 50, 'x': 0.5, 'y': 0.2},
        ],
      },
      {
        'name': 'Second Floor',
        'description': 'Exhibition & Networking',
        'locations': [
          {'name': 'Exhibition Hall', 'type': 'exhibition', 'capacity': 2000, 'x': 0.5, 'y': 0.5},
          {'name': 'Networking Lounge', 'type': 'networking', 'capacity': 300, 'x': 0.3, 'y': 0.3},
          {'name': 'Cafeteria', 'type': 'food', 'capacity': 200, 'x': 0.7, 'y': 0.3},
          {'name': 'Outdoor Terrace', 'type': 'outdoor', 'capacity': 150, 'x': 0.5, 'y': 0.8},
        ],
      },
    ];

    final venueHighlights = [
      {
        'title': 'Main Hall A',
        'subtitle': 'Keynote Sessions',
        'image': Icons.mic,
        'color': primaryGreen,
      },
      {
        'title': 'Exhibition Hall',
        'subtitle': 'Sponsors & Partners',
        'image': Icons.business,
        'color': accentGold,
      },
      {
        'title': 'Networking Lounge',
        'subtitle': 'Connect & Collaborate',
        'image': Icons.people,
        'color': darkGreen,
      },
      {
        'title': 'Workshop Rooms',
        'subtitle': 'Interactive Sessions',
        'image': Icons.school,
        'color': navyBlue,
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Stack(
        children: [
          // Main Content
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // App Bar with Parallax
              SliverAppBar(
                expandedHeight: 180,
                pinned: true,
                stretch: true,
                backgroundColor: navyBlue,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    'Venue Map',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w900,
                      fontSize: 24,
                      color: Colors.white,
                    ),
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [darkGreen, primaryGreen],
                      ),
                    ),
                    child: Stack(
                      children: [
                        // Geometric pattern
                        ...List.generate(20, (index) {
                          return Positioned(
                            left: (index % 4) * 100.0,
                            top: (index ~/ 4) * 60.0,
                            child: Transform.rotate(
                              angle: math.pi / 4,
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.1),
                                    width: 1,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                navyBlue.withOpacity(0.5),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),

              // Floor Selector with Wormhole Transition
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Floor',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: navyBlue,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Progress indicator
                      Row(
                        children: List.generate(floors.length, (index) {
                          final isActive = currentFloor.value == index;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                wormholeController.forward(from: 0);
                                Future.delayed(const Duration(milliseconds: 400), () {
                                  currentFloor.value = index;
                                });
                              },
                              child: Container(
                                margin: EdgeInsets.only(right: index < floors.length - 1 ? 8 : 0),
                                height: 8,
                                decoration: BoxDecoration(
                                  gradient: isActive
                                      ? LinearGradient(
                                          colors: [primaryGreen, darkGreen],
                                        )
                                      : null,
                                  color: isActive ? null : Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(4),
                                  boxShadow: isActive
                                      ? [
                                          BoxShadow(
                                            color: primaryGreen.withOpacity(0.4),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 16),
                      // Floor chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          children: List.generate(floors.length, (index) {
                            final floor = floors[index];
                            final isActive = currentFloor.value == index;
                            return GestureDetector(
                              onTap: () {
                                wormholeController.forward(from: 0);
                                Future.delayed(const Duration(milliseconds: 400), () {
                                  currentFloor.value = index;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: const EdgeInsets.only(right: 12),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  gradient: isActive
                                      ? LinearGradient(
                                          colors: [primaryGreen, darkGreen],
                                        )
                                      : null,
                                  color: isActive ? null : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: isActive
                                          ? primaryGreen.withOpacity(0.3)
                                          : Colors.grey.shade200,
                                      blurRadius: isActive ? 12 : 8,
                                      offset: Offset(0, isActive ? 4 : 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      floor['name'] as String,
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        color: isActive ? Colors.white : navyBlue,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      floor['description'] as String,
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: isActive
                                            ? Colors.white.withOpacity(0.9)
                                            : Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Interactive Map with Depth of Field
              SliverToBoxAdapter(
                child: AnimatedBuilder(
                  animation: wormholeController,
                  builder: (context, child) {
                    // Wormhole effect
                    final wormholeValue = wormholeController.value;
                    final scale = 1.0 - (wormholeValue * 0.3);
                    final blur = wormholeValue * 10;
                    
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        margin: const EdgeInsets.all(16),
                        height: 400,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.shade300,
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Stack(
                            children: [
                              // Map background
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Colors.grey.shade100,
                                      Colors.grey.shade200,
                                    ],
                                  ),
                                ),
                              ),
                              // Grid pattern
                              CustomPaint(
                                size: Size.infinite,
                                painter: GridPainter(),
                              ),
                              // Locations
                              ...List.generate(
                                (floors[currentFloor.value]['locations'] as List).length,
                                (index) {
                                  final location = (floors[currentFloor.value]['locations'] as List)[index];
                                  return _buildLocationPin(
                                    location,
                                    index,
                                    selectedLocation,
                                    scaleController,
                                    primaryGreen,
                                    accentGold,
                                    navyBlue,
                                  );
                                },
                              ),
                              // Blur overlay for wormhole effect
                              if (blur > 0)
                                BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                                  child: Container(
                                    color: Colors.white.withOpacity(wormholeValue * 0.5),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Parallax Carousel - Venue Highlights
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Venue Highlights',
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: navyBlue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 180,
                      child: PageView.builder(
                        controller: pageController,
                        physics: const BouncingScrollPhysics(),
                        itemCount: venueHighlights.length,
                        itemBuilder: (context, index) {
                          return _buildHighlightCard(
                            venueHighlights[index],
                            index,
                            pageController,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build Location Pin with Ripple Effect
  Widget _buildLocationPin(
    Map<String, dynamic> location,
    int index,
    ValueNotifier<int?> selectedLocation,
    AnimationController scaleController,
    Color primaryGreen,
    Color accentGold,
    Color navyBlue,
  ) {
    final isSelected = selectedLocation.value == index;
    final x = (location['x'] as double) ;
    final y = (location['y'] as double);

    Color pinColor = primaryGreen;
    IconData pinIcon = Icons.place;
    
    switch (location['type'] as String) {
      case 'hall':
        pinColor = primaryGreen;
        pinIcon = Icons.meeting_room;
        break;
      case 'workshop':
        pinColor = accentGold;
        pinIcon = Icons.school;
        break;
      case 'exhibition':
        pinColor = navyBlue;
        pinIcon = Icons.storefront;
        break;
      case 'lounge':
      case 'networking':
        pinColor = const Color(0xFF006837);
        pinIcon = Icons.people;
        break;
      case 'food':
        pinColor = const Color(0xFFFDB913);
        pinIcon = Icons.restaurant;
        break;
    }

    return Builder(
      builder: (context) {
        final screenWidth = MediaQuery.of(context).size.width - 32; // Account for margins
        
        return Positioned(
          left: (screenWidth * x) - 24,
          top: 400 * y - 24,
          child: GestureDetector(
        onTap: () {
          selectedLocation.value = isSelected ? null : index;
          if (!isSelected) {
            scaleController.forward(from: 0);
          }
        },
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: isSelected ? 1.0 : 0.0),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          builder: (context, value, child) {
            return Transform.scale(
              scale: 1.0 + (value * 0.3),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Ripple effect
                  if (isSelected)
                    ...List.generate(3, (rippleIndex) {
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: Duration(milliseconds: 1000 + (rippleIndex * 200)),
                        curve: Curves.easeOut,
                        builder: (context, rippleValue, child) {
                          return Positioned(
                            left: -24,
                            top: -24,
                            child: Container(
                              width: 48 + (rippleValue * 48),
                              height: 48 + (rippleValue * 48),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: pinColor.withOpacity(1.0 - rippleValue),
                                  width: 2,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  // Pin
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: pinColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: pinColor.withOpacity(0.4),
                          blurRadius: isSelected ? 20 : 12,
                          spreadRadius: isSelected ? 4 : 0,
                        ),
                      ],
                    ),
                    child: Icon(
                      pinIcon,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  // Info card
                  if (isSelected)
                    Positioned(
                      top: 56,
                      left: -60,
                      child: Container(
                        width: 168,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              location['name'] as String,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: navyBlue,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.people, size: 12, color: Colors.grey.shade600),
                                const SizedBox(width: 4),
                                Text(
                                  'Capacity: ${location['capacity']}',
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 200.ms)
                          .scale(begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack),
                    ),
                ],
              ),
            );
          },
        ),
      )
          .animate(delay: Duration(milliseconds: index * 100))
          .fadeIn()
          .scale(begin: const Offset(0, 0), curve: Curves.easeOutBack),
        );
      },
    );
  }

  /// Build Highlight Card with Parallax
  Widget _buildHighlightCard(
    Map<String, dynamic> highlight,
    int index,
    PageController pageController,
  ) {
    return AnimatedBuilder(
      animation: pageController,
      builder: (context, child) {
        double value = 1.0;
        if (pageController.position.haveDimensions) {
          value = (pageController.page ?? 0) - index;
          value = (1 - (value.abs() * 0.3)).clamp(0.7, 1.0);
        }
        
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    highlight['color'] as Color,
                    (highlight['color'] as Color).withOpacity(0.8),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: (highlight['color'] as Color).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -20,
                    top: -20,
                    child: Icon(
                      highlight['image'] as IconData,
                      size: 120,
                      color: Colors.white.withOpacity(0.2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(
                          highlight['image'] as IconData,
                          color: Colors.white,
                          size: 40,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          highlight['title'] as String,
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          highlight['subtitle'] as String,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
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
}

/// Grid Painter for Map Background
class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const gridSize = 40.0;
    
    // Vertical lines
    for (double i = 0; i < size.width; i += gridSize) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i, size.height),
        paint,
      );
    }
    
    // Horizontal lines
    for (double i = 0; i < size.height; i += gridSize) {
      canvas.drawLine(
        Offset(0, i),
        Offset(size.width, i),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
