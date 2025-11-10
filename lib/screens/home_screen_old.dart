import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import '../services/api_service.dart';
import '../utils/token_manager.dart';
import 'agenda_screen.dart';
import 'speakers_screen.dart';
import 'networking_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

/// Digital Nigeria 2025 - Modern Home/Dashboard Screen
///
/// Features:
/// - High-impact header with event branding
/// - Next Up Card (personalized agenda)
/// - Live Updates Feed (recent notifications)
/// - Quick Action Grid (Agenda, Networking, Speakers)
/// - Fixed bottom navigation bar
/// - Responsive design with modern aesthetics

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  
  late AnimationController _headerController;
  late AnimationController _cardController;
  late AnimationController _gridController;
  late AnimationController _breathController;
  late AnimationController _floatController;
  late Animation<double> _headerAnimation;
  late Animation<double> _cardAnimation;
  late Animation<double> _gridAnimation;
  late Animation<double> _breathAnimation;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    
    _headerController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _cardController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    
    _gridController = AnimationController(
      duration: Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _breathController = AnimationController(
      duration: Duration(milliseconds: 3000),
      vsync: this,
    )..repeat(reverse: true);
    
    _floatController = AnimationController(
      duration: Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    
    _headerAnimation = CurvedAnimation(
      parent: _headerController,
      curve: Curves.elasticOut,
    );
    
    _cardAnimation = CurvedAnimation(
      parent: _cardController,
      curve: Curves.easeOutBack,
    );
    
    _gridAnimation = CurvedAnimation(
      parent: _gridController,
      curve: Curves.easeOutCubic,
    );
    
    _breathAnimation = Tween<double>(
      begin: 1.0,
      end: 1.02,
    ).animate(CurvedAnimation(
      parent: _breathController,
      curve: Curves.easeInOut,
    ));
    
    _floatAnimation = Tween<double>(
      begin: 0.0,
      end: 10.0,
    ).animate(CurvedAnimation(
      parent: _floatController,
      curve: Curves.easeInOut,
    ));
    
    // Staggered animations
    _headerController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _cardController.forward();
    });
    Future.delayed(const Duration(milliseconds: 600), () {
      _gridController.forward();
    });
  }

  @override
  void dispose() {
    _headerController.dispose();
    _cardController.dispose();
    _gridController.dispose();
    _breathController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  // Live Data - Simulating database data (would come from API in production)
  final List<Map<String, dynamic>> _agendaItems = [
    {
      'id': 1,
      'title': 'Opening Ceremony',
      'speaker': 'President Muhammadu Buhari',
      'time': '09:00 AM',
      'date': '2025-10-30',
      'location': 'Main Auditorium',
      'type': 'ceremony',
      'isNext': true,
    },
    {
      'id': 2,
      'title': 'Digital Transformation Panel',
      'speaker': 'Tech Leaders Panel',
      'time': '11:00 AM',
      'date': '2025-10-30',
      'location': 'Conference Hall A',
      'type': 'panel',
      'isNext': false,
    },
    {
      'id': 3,
      'title': 'AI & Innovation Workshop',
      'speaker': 'Dr. Ada Lovelace',
      'time': '02:00 PM',
      'date': '2025-10-30',
      'location': 'Workshop Room 1',
      'type': 'workshop',
      'isNext': false,
    },
  ];

  final List<Map<String, dynamic>> _notifications = [
    {
      'id': 1,
      'title': 'Welcome to Digital Nigeria 2025!',
      'message': 'Your registration has been confirmed. Welcome to the premier digital event!',
      'time': '2 hours ago',
      'type': 'welcome',
      'isRead': false,
    },
    {
      'id': 2,
      'title': 'Agenda Update',
      'message': 'Opening Ceremony has been moved to 9:00 AM. Don\'t miss it!',
      'time': '4 hours ago',
      'type': 'update',
      'isRead': false,
    },
    {
      'id': 3,
      'title': 'Networking Opportunity',
      'message': 'Join the Tech Leaders networking session in the VIP Lounge at 3:00 PM.',
      'time': '6 hours ago',
      'type': 'networking',
      'isRead': true,
    },
  ];

  final List<Map<String, dynamic>> _speakers = [
    {
      'id': 1,
      'name': 'President Muhammadu Buhari',
      'title': 'President of Nigeria',
      'company': 'Federal Government',
      'image': 'https://via.placeholder.com/100',
      'bio': 'Leader of Nigeria\'s digital transformation journey.',
    },
    {
      'id': 2,
      'name': 'Dr. Ada Lovelace',
      'title': 'Chief Innovation Officer',
      'company': 'TechCorp Nigeria',
      'image': 'https://via.placeholder.com/100',
      'bio': 'Pioneer in AI and digital innovation across Africa.',
    },
  ];

  // Brand Colors
  static const Color primaryGreen = Color(0xFF00A651);
  static const Color darkGreen = Color(0xFF006837);
  static const Color accentGold = Color(0xFFD4AF37);
  static const Color navyBlue = Color(0xFF1A1F3A);
  static const Color lightGrey = Color(0xFFF5F5F5);
  static const Color pureWhite = Color(0xFFFFFFFF);

  // Get next agenda item
  Map<String, dynamic>? get _nextAgendaItem {
    try {
      return _agendaItems.firstWhere(
        (item) => item['isNext'] == true,
      );
    } catch (e) {
      return _agendaItems.isNotEmpty ? _agendaItems[0] : null;
    }
  }

  // Get recent notifications (limit to 3)
  List<Map<String, dynamic>> get _recentNotifications {
    return _notifications.take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _breathAnimation,
      builder: (context, child) => Transform.scale(
        scale: _breathAnimation.value,
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // High-Impact Header with animation
                AnimatedBuilder(
                  animation: _headerAnimation,
                  builder: (context, child) => Transform.scale(
                    scale: _headerAnimation.value,
                    child: _buildHeader(),
                  ),
                ),

                // Next Up Card with slide animation
                if (_nextAgendaItem != null)
                  AnimatedBuilder(
                    animation: _cardAnimation,
                    builder: (context, child) => SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                      ).animate(_cardAnimation),
                      child: FadeTransition(
                        opacity: _cardAnimation,
                        child: _buildNextUpCard(),
                      ),
                    ),
                  ),

                const SizedBox(height: 24),

                // Live Updates Feed with staggered animation
                AnimatedBuilder(
                  animation: _gridAnimation,
                  builder: (context, child) => FadeTransition(
                    opacity: _gridAnimation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.2),
                        end: Offset.zero,
                      ).animate(_gridAnimation),
                      child: _buildLiveUpdatesFeed(),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Quick Action Grid with scale animation
                AnimatedBuilder(
                  animation: _gridAnimation,
                  builder: (context, child) => Transform.scale(
                    scale: _gridAnimation.value,
                    child: _buildQuickActionGrid(),
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryGreen, darkGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: primaryGreen.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Logo/Brand with floating animation
          AnimatedBuilder(
            animation: _floatAnimation,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, -_floatAnimation.value),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: pureWhite.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.computer,
                  size: 48,
                  color: pureWhite,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'DIGITAL NIGERIA 2025',
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: pureWhite,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Shaping the Future of Digital Innovation',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: pureWhite.withOpacity(0.9),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNextUpCard() {
    final item = _nextAgendaItem!;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: pureWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accentGold.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.access_time,
                  color: accentGold,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NEXT UP',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: accentGold,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      item['time'],
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: navyBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            item['title'],
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: navyBlue,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'by ${item['speaker']}',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.location_on,
                size: 16,
                color: Colors.grey[500],
              ),
              const SizedBox(width: 4),
              Text(
                item['location'],
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLiveUpdatesFeed() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Live Updates',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: navyBlue,
            ),
          ),
          const SizedBox(height: 16),
          ..._recentNotifications.map((notification) => _buildNotificationCard(notification)),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    return StatefulBuilder(
      builder: (context, setState) {
        bool isPressed = false;
        return TweenAnimationBuilder(
          duration: Duration(milliseconds: 600),
          tween: Tween<double>(begin: 0, end: 1),
          curve: Curves.easeOutBack,
          builder: (context, double value, child) {
            return Transform.scale(
              scale: value * (isPressed ? 0.98 : 1.0),
              child: Opacity(
                opacity: value,
                child: child,
              ),
            );
          },
          child: GestureDetector(
            onTapDown: (_) => setState(() => isPressed = true),
            onTapUp: (_) => setState(() => isPressed = false),
            onTapCancel: () => setState(() => isPressed = false),
            onTap: () {
              // Mark as read when tapped
              if (!notification['isRead']) {
                setState(() {
                  notification['isRead'] = true;
                });
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: pureWhite,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: isPressed ? primaryGreen.withOpacity(0.2) : Colors.black.withOpacity(0.05),
                    blurRadius: isPressed ? 20 : 10,
                    offset: Offset(0, isPressed ? 8 : 4),
                  ),
                ],
                border: Border.all(
                  color: isPressed ? primaryGreen.withOpacity(0.3) : Colors.transparent,
                  width: isPressed ? 1 : 0,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getNotificationColor(notification['type']).withOpacity(isPressed ? 0.2 : 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _getNotificationIcon(notification['type']),
                      color: _getNotificationColor(notification['type']),
                      size: isPressed ? 22 : 20,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notification['title'],
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: navyBlue,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          notification['message'],
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: Colors.grey[600],
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          notification['time'],
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!notification['isRead'])
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: primaryGreen,
                        shape: BoxShape.circle,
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

  Widget _buildQuickActionGrid() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: navyBlue,
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            children: [
              _buildActionCard(
                'Agenda',
                Icons.calendar_today,
                primaryGreen,
                () {
                  // Navigate to Agenda screen via AppLayout bottom nav
                  Navigator.pushNamed(context, '/agenda');
                },
              ),
              _buildActionCard(
                'Networking',
                Icons.people,
                accentGold,
                () {
                  // Navigate to Networking screen via AppLayout bottom nav
                  Navigator.pushNamed(context, '/networking');
                },
              ),
              _buildActionCard(
                'Speakers',
                Icons.mic,
                navyBlue,
                () {
                  // Navigate to Speakers screen via AppLayout bottom nav
                  Navigator.pushNamed(context, '/speakers');
                },
              ),
              _buildActionCard(
                'Venue Map',
                Icons.map,
                darkGreen,
                () => _showVenueMap(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return StatefulBuilder(
      builder: (context, setState) {
        bool isPressed = false;
        return TweenAnimationBuilder(
          duration: Duration(milliseconds: 600),
          tween: Tween<double>(begin: 0, end: 1),
          curve: Curves.easeOutBack,
          builder: (context, double value, child) {
            return Transform.scale(
              scale: value * (isPressed ? 0.95 : 1.0),
              child: Opacity(
                opacity: value,
                child: child,
              ),
            );
          },
          child: GestureDetector(
            onTapDown: (_) => setState(() => isPressed = true),
            onTapUp: (_) => setState(() => isPressed = false),
            onTapCancel: () => setState(() => isPressed = false),
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: pureWhite,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: isPressed ? color.withOpacity(0.3) : Colors.black.withOpacity(0.1),
                    blurRadius: isPressed ? 25 : 15,
                    offset: Offset(0, isPressed ? 12 : 8),
                  ),
                ],
                border: Border.all(
                  color: isPressed ? color.withOpacity(0.5) : Colors.transparent,
                  width: isPressed ? 2 : 0,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: color.withOpacity(isPressed ? 0.2 : 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      icon,
                      size: isPressed ? 36 : 32,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: navyBlue,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'welcome':
        return primaryGreen;
      case 'update':
        return accentGold;
      case 'networking':
        return navyBlue;
      default:
        return primaryGreen;
    }
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'welcome':
        return Icons.waving_hand;
      case 'update':
        return Icons.update;
      case 'networking':
        return Icons.handshake;
      default:
        return Icons.info;
    }
  }

  void _showVenueMap() {
    // TODO: Implement venue map screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Venue Map coming soon!')),
    );
  }
}
