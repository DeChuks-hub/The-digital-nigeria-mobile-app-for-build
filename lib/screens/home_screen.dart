import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:sprung/sprung.dart';
import '../services/api_service.dart';
import '../services/api_service_v2.dart';
import '../data/upcoming_sessions_service.dart';
import '../data/agenda_service.dart';
import '../utils/token_manager.dart';
import '../utils/responsive.dart';
import '../widgets/fixed_bottom_nav.dart';
import '../widgets/video_background.dart';
import 'agenda_screen.dart';
import 'speakers_screen.dart';
import 'networking_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'live_feed_screen.dart';
import 'venue_map_screen.dart';
import 'exhibitors_sponsors_screen.dart';

/// 🚀 REVOLUTIONARY ULTRA-ANIMATED HOME SCREEN
/// 
/// Features:
/// - High-impact animated header with Digital Nigeria branding
/// - Fixed, responsive bottom tab navigation
/// - Next Up Card with ultra animations
/// - Live Updates Feed (3 most recent notifications)
/// - Quick Action Grid (Agenda, Networking, Profile/Speakers)
/// - Extreme beauty, interactivity, and transitions throughout

class HomeScreen extends HookWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Ultra animation controllers
    final headerController = useAnimationController(
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);
    
    final cardController = useAnimationController(
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);
    
    final pulseController = useAnimationController(
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    
    final floatController = useAnimationController(
      duration: const Duration(milliseconds: 4000),
    )..repeat(reverse: true);
    
    // Current tab state
    final currentTab = useState(0);
    
    // Starred sessions count
    final starredCount = useState(0);
    
    // Total agenda count
    final agendaCount = useState(0);
    
    // Mock data - replace with real API calls
    final nextSession = useState<Map<String, dynamic>?>(null);
    final liveUpdates = useState<List<Map<String, dynamic>>>([
      {
        'title': 'Keynote Starting Soon',
        'time': '2 minutes ago',
        'icon': Icons.campaign,
        'color': const Color(0xFF00A651),
      },
      {
        'title': 'New Speaker Added',
        'time': '15 minutes ago',
        'icon': Icons.person_add,
        'color': const Color(0xFFFDB913),
      },
      {
        'title': 'Networking Event at 3 PM',
        'time': '1 hour ago',
        'icon': Icons.groups,
        'color': const Color(0xFF006837),
      },
    ]);
    
    // Load data on mount
    useEffect(() {
      // Load starred sessions count
      Future<void> loadStarredCount() async {
        final prefs = await SharedPreferences.getInstance();
        final saved = prefs.getStringList('starred_sessions') ?? [];
        starredCount.value = saved.length;
      }
      
      // Load upcoming sessions from API
      Future<void> loadUpcomingSessions() async {
        try {
          final sessions = await UpcomingSessionsService.fetchUpcomingSessions();
          if (sessions.isNotEmpty) {
            final first = sessions.first;
            nextSession.value = {
              'title': first.title,
              'speaker': first.speaker ?? 'TBA',
              'time': first.time ?? '${first.startTime ?? ''} - ${first.endTime ?? ''}',
              'location': first.location ?? 'TBA',
              'type': first.type ?? 'Session',
            };
          }
        } catch (e) {
          print('Error loading upcoming sessions: $e');
          // Keep nextSession as null if API fails
        }
      }
      
      // Load total agenda count
      Future<void> loadAgendaCount() async {
        try {
          final agendas = await AgendaService.fetchAgendas();
          agendaCount.value = agendas.length;
        } catch (e) {
          print('Error loading agenda count: $e');
          // Keep default value of 0
        }
      }
      
      // Load live updates from API
      Future<void> loadLiveUpdates() async {
        try {
          final apiService = ApiServiceV2();
          final response = await apiService.getEventUpdates();
          
          if (response['success'] == true && response['data'] != null) {
            final updates = response['data'] as List<dynamic>;
            final formattedUpdates = updates.take(3).map((update) {
              return {
                'title': update['title'] ?? update['message'] ?? 'Event Update',
                'time': _formatTimeAgo(update['created_at'] ?? update['updated_at'] ?? ''),
                'icon': Icons.campaign,
                'color': const Color(0xFF00A651),
              };
            }).toList();
            
            if (formattedUpdates.isNotEmpty) {
              liveUpdates.value = formattedUpdates;
            }
          }
        } catch (e) {
          print('Error loading live updates: $e');
          // Keep mock data if API fails
        }
      }
      
      loadStarredCount();
      loadUpcomingSessions();
      loadAgendaCount();
      loadLiveUpdates();
      
      return null;
    }, []);
    
    // Digital Nigeria Brand Colors
    const Color primaryGreen = Color(0xFF00A651);
    const Color darkGreen = Color(0xFF006837);
    const Color accentGold = Color(0xFFFDB913);
    const Color navyBlue = Color(0xFF1A1F3A);
    const Color lightGrey = Color(0xFFF5F5F5);
    const Color darkGrey = Color(0xFF666666);
    const Color pureWhite = Color(0xFFFFFFFF);
    const Color textDark = Color(0xFF2D2D2D);

    return Scaffold(
      backgroundColor: lightGrey,
      body: SafeArea(
        child: Column(
          children: [
                // 🎨 ULTRA-ANIMATED HEADER
                _buildUltraHeader(
                  headerController,
                  pulseController,
                  primaryGreen,
                  darkGreen,
                  pureWhite,
                  context,
                  starredCount.value,
                  agendaCount.value,
                ),
                
                // 📜 SCROLLABLE CONTENT
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.responsivePadding,
                      ),
                      child: Column(
                        children: AnimationConfiguration.toStaggeredList(
                          duration: const Duration(milliseconds: 400),
                          childAnimationBuilder: (widget) => SlideAnimation(
                            verticalOffset: 50.0,
                        curve: Sprung.overDamped,
                        child: FadeInAnimation(
                          curve: Curves.easeOutCubic,
                          child: widget,
                        ),
                      ),
                      children: [
                        const SizedBox(height: 24),
                        
                        // 🎯 NEXT UP CARD
                        _buildNextUpCard(
                          nextSession.value,
                          cardController,
                          floatController,
                          primaryGreen,
                          darkGreen,
                          accentGold,
                          navyBlue,
                          pureWhite,
                          textDark,
                        ),
                        
                        const SizedBox(height: 28),
                        
                        // 📢 LIVE UPDATES FEED
                        _buildLiveUpdatesFeed(
                          liveUpdates.value,
                          pulseController,
                          primaryGreen,
                          navyBlue,
                          pureWhite,
                          textDark,
                          darkGrey,
                          context,
                        ),
                        
                        const SizedBox(height: 28),
                        
                        // ⚡ QUICK ACTION GRID
                        _buildQuickActionGrid(
                          context,
                          cardController,
                          primaryGreen,
                          darkGreen,
                          accentGold,
                          navyBlue,
                          pureWhite,
                          textDark,
                        ),
                        
                        const SizedBox(height: 100), // Space for bottom nav
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      
      // 🎯 FIXED RESPONSIVE BOTTOM TAB BAR
      bottomNavigationBar: FixedBottomNav(currentIndex: 0),
    );
  }

  /// 🎨 ULTRA-ANIMATED HEADER
  Widget _buildUltraHeader(
    AnimationController headerController,
    AnimationController pulseController,
    Color primaryGreen,
    Color darkGreen,
    Color pureWhite,
    BuildContext context,
    int starredCount,
    int agendaCount,
  ) {
    return AnimatedBuilder(
      animation: Listenable.merge([headerController, pulseController]),
      builder: (context, child) {
        final headerValue = headerController.value;
        final pulseValue = pulseController.value;
        
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                primaryGreen,
                Color.lerp(primaryGreen, darkGreen, headerValue)!,
                darkGreen,
                Color.lerp(darkGreen, const Color(0xFF004225), headerValue)!,
              ],
              stops: [0.0, headerValue * 0.5, 0.7, 1.0],
            ),
            boxShadow: [
              BoxShadow(
                color: primaryGreen.withOpacity(0.4 + pulseValue * 0.3),
                blurRadius: 25 + pulseValue * 15,
                offset: Offset(0, 8 + pulseValue * 4),
                spreadRadius: 3,
              ),
              BoxShadow(
                color: darkGreen.withOpacity(0.2),
                blurRadius: 40,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              // 🎨 ANIMATED PATTERN BACKGROUND
              Positioned.fill(
                child: CustomPaint(
                  painter: HeaderPatternPainter(
                    animationValue: headerValue,
                    pulseValue: pulseValue,
                  ),
                ),
              ),
              
              // 💫 MAIN CONTENT
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  children: [
                    // Top Row: Logo, Title, Stats, Notifications
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // 🎯 ANIMATED LOGO WITH HALO
                        Transform.scale(
                          scale: 1.0 + (pulseValue * 0.06),
                          child: Container(
                            width: 62,
                            height: 62,
                            decoration: BoxDecoration(
                              color: primaryGreen,  // ✅ Changed to green background
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: primaryGreen.withOpacity(0.5 + pulseValue * 0.3),
                                  blurRadius: 20 + pulseValue * 10,
                                  spreadRadius: 4 + pulseValue * 3,
                                ),
                                BoxShadow(
                                  color: const Color(0xFFFDB913).withOpacity(0.3),
                                  blurRadius: 30,
                                  spreadRadius: 6,
                                ),
                              ],
                              border: Border.all(
                                color: pureWhite.withOpacity(0.8),
                                width: 3,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Image.asset(
                                'images/digital_nigeria_logo.png',
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(Icons.event, color: Color(0xFF00A651), size: 28);
                                },
                              ),
                            ),
                          ),
                        )
                            .animate(onPlay: (controller) => controller.repeat())
                            .rotate(begin: 0, end: 0.015, duration: 2500.ms, curve: Curves.easeInOut)
                            .then()
                            .rotate(begin: 0.015, end: 0, duration: 2500.ms, curve: Curves.easeInOut),
                        
                        const SizedBox(width: 16),
                        
                        // 🎯 TITLE & EVENT INFO - More Comprehensive
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Main Title with Gradient Shimmer
                              ShaderMask(
                                shaderCallback: (bounds) => LinearGradient(
                                  colors: [
                                    pureWhite,
                                    primaryGreen.withOpacity(0.9),
                                    pureWhite,
                                    pureWhite,
                                  ],
                                  stops: [0.0, headerValue * 0.5, headerValue, 1.0],
                                ).createShader(bounds),
                                child: Text(
                                  'DIGITAL NIGERIA INTERNATIONAL CONFERENCE',
                                  style: GoogleFonts.inter(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    color: pureWhite,
                                    letterSpacing: 2.2,
                                    height: 1.1,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 5),
                              
                              // Event Badge with Shimmer
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      const Color(0xFFFDB913).withOpacity(0.3),
                                      const Color(0xFFFDB913).withOpacity(0.15),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFFDB913).withOpacity(0.5),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFFDB913).withOpacity(0.3),
                                      blurRadius: 8,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.calendar_today,
                                      color: pureWhite,
                                      size: 12,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Conference 2025 • Day 1',
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: pureWhite,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                                  .animate(onPlay: (controller) => controller.repeat())
                                  .shimmer(duration: 3000.ms, color: const Color(0xFFFDB913).withOpacity(0.4)),
                            ],
                          ),
                        ),
                        
                        const SizedBox(width: 12),
                        
                        
                        // �🔔 NOTIFICATION BELL with Badge Count
                        InkWell(
                          onTap: () {
                            // Navigate to notifications
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const NotificationsScreen()),
                            );
                          },
                          borderRadius: BorderRadius.circular(25),
                          child: Transform.scale(
                            scale: 1.0 + (math.sin(pulseValue * math.pi) * 0.09),
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    pureWhite.withOpacity(0.25),
                                    pureWhite.withOpacity(0.15),
                                  ],
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: pureWhite.withOpacity(0.6),
                                  width: 2.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: pureWhite.withOpacity(0.3),
                                    blurRadius: 12,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Stack(
                                children: [
                                  Center(
                                    child: Icon(
                                      Icons.notifications_outlined,
                                      color: pureWhite,
                                      size: 24,
                                    ),
                                  ),
                                  
                                  // Pulsing Badge
                                  Positioned(
                                    top: 6,
                                    right: 6,
                                    child: Transform.scale(
                                      scale: 1.0 + (pulseValue * 0.3),
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [Color(0xFFFDB913), Color(0xFFFF6B35)],
                                          ),
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFFDB913).withOpacity(0.6 + pulseValue * 0.4),
                                              blurRadius: 8 + pulseValue * 4,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                          border: Border.all(
                                            color: pureWhite,
                                            width: 2,
                                          ),
                                        ),
                                        child: Text(
                                          '3',
                                          style: GoogleFonts.inter(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w900,
                                            color: pureWhite,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 18),
                    
                    // 📊 QUICK STATS ROW - Comprehensive Info
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            pureWhite.withOpacity(0.2),
                            pureWhite.withOpacity(0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: pureWhite.withOpacity(0.3),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(
                            icon: Icons.event_note,
                            label: 'Sessions',
                            value: agendaCount.toString(),
                            color: const Color(0xFFFDB913),
                            pulseValue: pulseValue,
                          ),
                          Container(
                            width: 1.5,
                            height: 30,
                            color: pureWhite.withOpacity(0.3),
                          ),
                          _buildStatItem(
                            icon: Icons.groups,
                            label: 'Attendees',
                            value: '500+',
                            color: pureWhite,
                            pulseValue: pulseValue,
                          ),
                          Container(
                            width: 1.5,
                            height: 30,
                            color: pureWhite.withOpacity(0.3),
                          ),
                          _buildStatItem(
                            icon: Icons.star,
                            label: 'My Schedule',
                            value: starredCount.toString(),
                            color: const Color(0xFFFDB913),
                            pulseValue: pulseValue,
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 200.ms, duration: 600.ms)
                        .slideY(begin: -0.2, end: 0, curve: Curves.easeOut),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  
  // Helper widget for stat items
  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required double pulseValue,
  }) {
    const pureWhite = Color(0xFFFFFFFF);
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.scale(
          scale: 1.0 + (pulseValue * 0.05),
          child: Icon(
            icon,
            color: color,
            size: 22,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: pureWhite,
            letterSpacing: 0.5,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: pureWhite.withOpacity(0.8),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  /// 🎯 NEXT UP CARD WITH ULTRA ANIMATIONS
  Widget _buildNextUpCard(
    Map<String, dynamic>? session,
    AnimationController cardController,
    AnimationController floatController,
    Color primaryGreen,
    Color darkGreen,
    Color accentGold,
    Color navyBlue,
    Color pureWhite,
    Color textDark,
  ) {
    if (session == null) {
      return _buildLoadingCard(cardController, primaryGreen, pureWhite);
    }
    
    return AnimatedBuilder(
      animation: Listenable.merge([cardController, floatController]),
      builder: (context, child) {
        final cardValue = cardController.value;
        final floatValue = floatController.value;
        
        return Transform.translate(
          offset: Offset(0, math.sin(floatValue * math.pi) * 3),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  primaryGreen,
                  Color.lerp(primaryGreen, darkGreen, cardValue)!,
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: primaryGreen.withOpacity(0.4 + cardValue * 0.2),
                  blurRadius: 25 + cardValue * 10,
                  offset: Offset(0, 10 + cardValue * 5),
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🏷️ LABEL
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: pureWhite.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: pureWhite.withOpacity(0.5),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.access_time, color: pureWhite, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            'NEXT UP',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: pureWhite,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    )
                        .animate(onPlay: (controller) => controller.repeat())
                        .shimmer(duration: 2000.ms, color: pureWhite.withOpacity(0.4)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: accentGold,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: accentGold.withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Text(
                        session['type'] ?? 'Session',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: navyBlue,
                          letterSpacing: 0.8,
                        ),
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 300.ms)
                        .scale(begin: const Offset(0.0, 0.0), end: const Offset(1.0, 1.0), curve: Sprung.overDamped),
                  ],
                ),
                
                const SizedBox(height: 20),
                
                // 📝 SESSION TITLE
                Text(
                  session['title'] ?? 'Upcoming Session',
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: pureWhite,
                    height: 1.3,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 100.ms, duration: 800.ms)
                    .slideX(begin: -0.2, end: 0, curve: Curves.easeOutCubic),
                
                const SizedBox(height: 16),
                
                // 🎤 SPEAKER
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: pureWhite.withOpacity(0.3),
                        shape: BoxShape.circle,
                        border: Border.all(color: pureWhite, width: 2),
                      ),
                      child: Icon(Icons.person, color: pureWhite, size: 20),
                    )
                        .animate(onPlay: (controller) => controller.repeat())
                        .scale(begin: const Offset(1.0, 1.0), end: const Offset(1.1, 1.1), duration: 1500.ms)
                        .then()
                        .scale(begin: const Offset(1.1, 1.1), end: const Offset(1.0, 1.0), duration: 1500.ms),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            session['speaker'] ?? 'Speaker TBA',
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: pureWhite,
                            ),
                          ),
                          Text(
                            session['time'] ?? 'Time TBA',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: pureWhite.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
                    .animate()
                    .fadeIn(delay: 200.ms, duration: 800.ms)
                    .slideX(begin: 0.2, end: 0, curve: Curves.easeOutCubic),
                
                const SizedBox(height: 16),
                
                // 📍 LOCATION
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: pureWhite.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.location_on, color: pureWhite, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        session['location'] ?? 'Location TBA',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: pureWhite,
                        ),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(delay: 300.ms, duration: 800.ms)
                    .slideY(begin: 0.3, end: 0, curve: Curves.easeOutCubic),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 💫 LOADING CARD SHIMMER
  Widget _buildLoadingCard(
    AnimationController cardController,
    Color primaryGreen,
    Color pureWhite,
  ) {
    return AnimatedBuilder(
      animation: cardController,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          height: 220,
          decoration: BoxDecoration(
            color: primaryGreen.withOpacity(0.1),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Shimmer.fromColors(
            baseColor: primaryGreen.withOpacity(0.2),
            highlightColor: pureWhite.withOpacity(0.3),
            child: Container(
              decoration: BoxDecoration(
                color: pureWhite,
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
        );
      },
    );
  }

  /// 📢 LIVE UPDATES FEED
  Widget _buildLiveUpdatesFeed(
    List<Map<String, dynamic>> updates,
    AnimationController pulseController,
    Color primaryGreen,
    Color navyBlue,
    Color pureWhite,
    Color textDark,
    Color darkGrey,
    BuildContext context,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 24,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [primaryGreen, primaryGreen.withOpacity(0.3)],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            )
                .animate(onPlay: (controller) => controller.repeat())
                .shimmer(duration: 2000.ms, color: primaryGreen.withOpacity(0.5)),
            const SizedBox(width: 12),
            Text(
              'Live Updates',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: navyBlue,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () {
                // Navigate to notifications
              },
              child: Text(
                'See All',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: primaryGreen,
                ),
              ),
            )
                .animate(onPlay: (controller) => controller.repeat())
                .shimmer(duration: 2500.ms, color: primaryGreen.withOpacity(0.3)),
          ],
        )
            .animate()
            .fadeIn(delay: 100.ms, duration: 600.ms)
            .slideX(begin: -0.2, end: 0),
        
        const SizedBox(height: 16),
        
        // Updates List
        ...List.generate(updates.length, (index) {
          final update = updates[index];
          return _buildUpdateCard(
            update,
            index,
            pulseController,
            pureWhite,
            textDark,
            darkGrey,
          );
        }),
      ],
    );
  }

  /// 📋 UPDATE CARD
  Widget _buildUpdateCard(
    Map<String, dynamic> update,
    int index,
    AnimationController pulseController,
    Color pureWhite,
    Color textDark,
    Color darkGrey,
  ) {
    return AnimatedBuilder(
      animation: pulseController,
      builder: (context, child) {
        return Container(
          margin: EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: pureWhite,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: (update['color'] as Color).withOpacity(0.15 + pulseController.value * 0.1),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      update['color'] as Color,
                      (update['color'] as Color).withOpacity(0.7),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  update['icon'] as IconData,
                  color: pureWhite,
                  size: 24,
                ),
              )
                  .animate(onPlay: (controller) => controller.repeat())
                  .rotate(begin: 0, end: 0.03, duration: 1500.ms)
                  .then()
                  .rotate(begin: 0.03, end: 0, duration: 1500.ms),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      update['title'] as String,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      update['time'] as String,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: darkGrey,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: darkGrey.withOpacity(0.5),
              ),
            ],
          ),
        )
            .animate()
            .fadeIn(delay: (100 * index).ms, duration: 600.ms)
            .slideX(begin: 0.3, end: 0, curve: Sprung.overDamped);
      },
    );
  }

  /// ⚡ QUICK ACTION GRID
  Widget _buildQuickActionGrid(
    BuildContext context,
    AnimationController cardController,
    Color primaryGreen,
    Color darkGreen,
    Color accentGold,
    Color navyBlue,
    Color pureWhite,
    Color textDark,
  ) {
    final actions = [
      {
        'title': 'My Agenda',
        'icon': Icons.calendar_today,
        'gradient': [primaryGreen, darkGreen],
        'screen': 'agenda',
      },
      {
        'title': 'Networking',
        'icon': Icons.groups,
        'gradient': [primaryGreen, darkGreen],
        'screen': 'networking',
      },
      {
        'title': 'Speakers',
        'icon': Icons.mic,
        'gradient': [primaryGreen, darkGreen],
        'screen': 'speakers',
      },
      {
        'title': 'Live Feed',
        'icon': Icons.rss_feed,
        'gradient': [primaryGreen, darkGreen],
        'screen': 'live_feed',
      },
      {
        'title': 'Venue Map',
        'icon': Icons.map,
        'gradient': [primaryGreen, darkGreen],
        'screen': 'venue_map',
      },
      {
        'title': 'Exhibitors',
        'icon': Icons.store,
        'gradient': [primaryGreen, darkGreen],
        'screen': 'exhibitors',
      },
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 24,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [primaryGreen, primaryGreen.withOpacity(0.3)],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Quick Actions',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: navyBlue,
              ),
            ),
          ],
        )
            .animate()
            .fadeIn(delay: 100.ms, duration: 600.ms)
            .slideX(begin: -0.2, end: 0),
        
        const SizedBox(height: 16),
        
        // Grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.4,
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final action = actions[index];
            return _buildActionCard(
              action,
              index,
              cardController,
              pureWhite,
              textDark,
              context,
            );
          },
        ),
      ],
    );
  }

  /// 🎯 ACTION CARD
  Widget _buildActionCard(
    Map<String, dynamic> action,
    int index,
    AnimationController cardController,
    Color pureWhite,
    Color textDark,
    BuildContext context,
  ) {
    return AnimatedBuilder(
      animation: cardController,
      builder: (context, child) {
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              // Navigate based on screen type
              Widget? screen;
              switch (action['screen'] as String) {
                case 'agenda':
                  screen = AgendaScreen();
                  break;
                case 'networking':
                  screen = NetworkingScreen();
                  break;
                case 'speakers':
                  screen = SpeakersScreen();
                  break;
                case 'live_feed':
                  screen = LiveFeedScreen();
                  break;
                case 'venue_map':
                  screen = const VenueMapScreen();
                  break;
                case 'exhibitors':
                  screen = const ExhibitorsSponsorsScreen();
                  break;
                default:
                  return;
              }
              if (screen != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => screen!),
                );
              }
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: action['gradient'] as List<Color>,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: (action['gradient'] as List<Color>)[0].withOpacity(0.4),
                    blurRadius: 15 + cardController.value * 8,
                    offset: Offset(0, 6 + cardController.value * 3),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Transform.scale(
                    scale: 1.0 + (cardController.value * 0.08),
                    child: Icon(
                      action['icon'] as IconData,
                      size: 40,
                      color: pureWhite,
                    ),
                  )
                      .animate(onPlay: (controller) => controller.repeat())
                      .rotate(begin: 0, end: 0.05, duration: 2000.ms)
                      .then()
                      .rotate(begin: 0.05, end: 0, duration: 2000.ms),
                  const SizedBox(height: 12),
                  Text(
                    action['title'] as String,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: pureWhite,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
            .animate()
            .fadeIn(delay: (150 * index).ms, duration: 800.ms)
            .scale(begin: const Offset(0.0, 0.0), end: const Offset(1.0, 1.0), curve: Sprung.overDamped);
      },
    );
  }

  /// 🎯 ULTRA BOTTOM NAVIGATION BAR
  Widget _buildUltraBottomNav(
    ValueNotifier<int> currentTab,
    Color primaryGreen,
    Color darkGrey,
    Color lightGrey,
    Color pureWhite,
    BuildContext context,
  ) {
    return ValueListenableBuilder<int>(
      valueListenable: currentTab,
      builder: (context, selected, child) {
        return Container(
          decoration: BoxDecoration(
            color: pureWhite,
            boxShadow: [
              BoxShadow(
                color: primaryGreen.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(Icons.home, 'Home', 0, selected, currentTab, primaryGreen, darkGrey),
                  _buildNavItem(Icons.calendar_today, 'Agenda', 1, selected, currentTab, primaryGreen, darkGrey),
                  _buildNavItem(Icons.groups, 'Network', 2, selected, currentTab, primaryGreen, darkGrey),
                  _buildNavItem(Icons.person, 'Profile', 3, selected, currentTab, primaryGreen, darkGrey),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// 🎯 NAV ITEM
  Widget _buildNavItem(
    IconData icon,
    String label,
    int index,
    int selected,
    ValueNotifier<int> currentTab,
    Color primaryGreen,
    Color darkGrey,
  ) {
    final isSelected = selected == index;
    
    return InkWell(
      onTap: () => currentTab.value = index,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryGreen.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? primaryGreen : darkGrey,
              size: 24,
            )
                .animate(target: isSelected ? 1 : 0)
                .scale(begin: const Offset(1.0, 1.0), end: const Offset(1.2, 1.2), curve: Sprung.overDamped),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? primaryGreen : darkGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimeAgo(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 0) {
        return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return 'Recently';
    }
  }
}

/// 🎨 HEADER PATTERN PAINTER - Animated Background
class HeaderPatternPainter extends CustomPainter {
  final double animationValue;
  final double pulseValue;

  HeaderPatternPainter({
    required this.animationValue,
    required this.pulseValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle geometric pattern with animation
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Colors.white.withOpacity(0.08 + pulseValue * 0.04);

    // Animated circular pattern
    final centerX = size.width * 0.8;
    final centerY = size.height * 0.3;
    
    for (int i = 0; i < 5; i++) {
      final radius = 20.0 + (i * 25) + (animationValue * 10);
      final opacity = 0.15 - (i * 0.02) + (pulseValue * 0.05);
      
      final circlePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = Colors.white.withOpacity(opacity);
      
      canvas.drawCircle(Offset(centerX, centerY), radius, circlePaint);
    }
    
    // Animated diagonal lines
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = Colors.white.withOpacity(0.06 + pulseValue * 0.03);
    
    for (double i = -size.height; i < size.width + size.height; i += 40) {
      final offset = animationValue * 20;
      canvas.drawLine(
        Offset(i + offset, 0),
        Offset(i + size.height + offset, size.height),
        linePaint,
      );
    }
    
    // Floating dots
    final dotPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white.withOpacity(0.12 + pulseValue * 0.08);
    
    for (int i = 0; i < 15; i++) {
      final x = (i * 60.0 + animationValue * 30) % size.width;
      final y = ((i * 23.0) + math.sin(animationValue * math.pi * 2 + i) * 10) % size.height;
      canvas.drawCircle(Offset(x, y), 2.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(HeaderPatternPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.pulseValue != pulseValue;
  }
}
