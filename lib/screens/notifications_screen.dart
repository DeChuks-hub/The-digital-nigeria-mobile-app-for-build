import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import 'dart:ui';
import '../widgets/fixed_bottom_nav.dart';

/// 🔔 Digital Nigeria 2025 - Ultra Animated Notifications Screen
class NotificationsScreen extends HookWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Brand Colors
    const primaryGreen = Color(0xFF00A651);
    const darkGreen = Color(0xFF006837);
    const accentGold = Color(0xFFFDB913);
    const navyBlue = Color(0xFF1A1F3A);
    const lightGrey = Color(0xFFF5F5F5);
    const pureWhite = Color(0xFFFFFFFF);
    const textDark = Color(0xFF2D2D2D);
    const blue = Color(0xFF3B82F6);
    const orange = Color(0xFFF59E0B);
    const red = Color(0xFFEF4444);
    
    // Animation controllers
    final parallaxCtrl = useAnimationController(duration: const Duration(milliseconds: 3000))..repeat(reverse: true);
    final carouselCtrl = useAnimationController(duration: const Duration(milliseconds: 2500))..repeat(reverse: true);
    final pulseCtrl = useAnimationController(duration: const Duration(milliseconds: 1800))..repeat(reverse: true);
    final wormholeCtrl = useAnimationController(duration: const Duration(milliseconds: 4000))..repeat();
    
    // Entrance animations - EXTREMELY OBVIOUS
    final fadeController = useAnimationController(
      duration: const Duration(milliseconds: 1500), // INCREASED from 800ms
    );
    
    final slideController = useAnimationController(
      duration: const Duration(milliseconds: 1200), // INCREASED from 600ms
    );
    
    // Start entrance animations
    useEffect(() {
      fadeController.forward();
      slideController.forward();
      return null;
    }, []);
    
    // State
    final readNotifs = useState<Set<int>>({});
    final hoveredIdx = useState<int?>(null);
    final expandedIdx = useState<int?>(null);
    
    // Mock notification data - chronological order
    final notifications = useMemoized(() => [
      {
        'id': 1,
        'title': 'Welcome to Digital Nigeria 2025!',
        'message': 'Your registration has been confirmed. Get ready for an amazing experience with cutting-edge sessions, networking opportunities, and industry insights.',
        'time': '2 hours ago',
        'icon': Icons.celebration,
        'color': primaryGreen,
        'priority': 'normal',
      },
      {
        'id': 2,
        'title': 'Room Change: Fintech Keynote moved to Hall B',
        'message': 'The Fintech Keynote session has been relocated to Hall B. Please update your schedule and arrive 10 minutes early.',
        'time': '3 hours ago',
        'icon': Icons.warning_amber,
        'color': orange,
        'priority': 'high',
      },
      {
        'id': 3,
        'title': 'AI Workshop Starting Soon',
        'message': 'AI & Innovation Workshop begins in 30 minutes at Conference Hall A. Don\'t miss this exciting session!',
        'time': '4 hours ago',
        'icon': Icons.access_time,
        'color': blue,
        'priority': 'normal',
      },
      {
        'id': 4,
        'title': 'Networking Opportunity - VIP Lounge',
        'message': 'Join the Tech Leaders networking session in VIP Lounge at 3:00 PM today. Connect with industry pioneers!',
        'time': '5 hours ago',
        'icon': Icons.people,
        'color': accentGold,
        'priority': 'normal',
      },
      {
        'id': 5,
        'title': 'Speaker Profile Updated',
        'message': 'Dr. Ada Lovelace has updated her session details. Check out the latest information and session topics!',
        'time': '6 hours ago',
        'icon': Icons.info,
        'color': blue,
        'priority': 'low',
      },
      {
        'id': 6,
        'title': 'Lunch Service Available',
        'message': 'Lunch will be served at the main dining hall from 12:00 PM to 2:00 PM. Enjoy a variety of local and international cuisine.',
        'time': '8 hours ago',
        'icon': Icons.restaurant,
        'color': primaryGreen,
        'priority': 'low',
      },
      {
        'id': 7,
        'title': 'URGENT: Cybersecurity Panel Venue Change',
        'message': 'Due to technical issues, the Cybersecurity Panel has been moved to Auditorium 2. Please proceed there immediately.',
        'time': '1 day ago',
        'icon': Icons.emergency,
        'color': red,
        'priority': 'urgent',
      },
    ]);
    
    // Count unread
    final unreadCount = useMemoized(() {
      return notifications.where((n) => !readNotifs.value.contains(n['id'])).length;
    }, [readNotifs.value]);
    
    return Scaffold(
      backgroundColor: lightGrey,
      body: FadeTransition(
        opacity: CurvedAnimation(
          parent: fadeController,
          curve: Curves.easeOutCubic,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Ultra-Enhanced Header with Wormhole Background
              SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, -1.5), // MUCH MORE DRAMATIC - was -0.5
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: slideController,
                  curve: Curves.elasticOut, // CHANGED to bouncy curve
                )),
                child: AnimatedBuilder(
                  animation: Listenable.merge([parallaxCtrl, pulseCtrl, wormholeCtrl]),
                  builder: (ctx, _) {
                final pv = parallaxCtrl.value;
                final pulse = pulseCtrl.value;
                final wh = wormholeCtrl.value;
                return Container(
                  height: 130,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color.lerp(primaryGreen, darkGreen, pv * 0.5)!, 
                        Color.lerp(primaryGreen, accentGold, math.sin(wh * math.pi) * 0.15)!, 
                        Color.lerp(darkGreen, primaryGreen, pv * 0.3)!
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(color: primaryGreen.withOpacity(0.4 + pulse * 0.3), blurRadius: 25, offset: Offset(0, 8)),
                      BoxShadow(color: accentGold.withOpacity(0.2), blurRadius: 40, offset: Offset(0, 12)),
                    ],
                  ),
                  child: CustomPaint(
                    painter: _NotificationWormholePainter(wh, primaryGreen, accentGold),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 0.5, sigmaY: 0.5),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            // Back Button
                            InkWell(
                              onTap: () => Navigator.pop(context),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [pureWhite.withOpacity(0.25), pureWhite.withOpacity(0.15)],
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: pureWhite.withOpacity(0.4), width: 1.5),
                                ),
                                child: Icon(Icons.arrow_back, color: pureWhite, size: 24),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // 3D Animated Bell Icon
                            Transform(
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.001)
                                ..rotateY(math.sin(pv * math.pi) * 0.3)
                                ..rotateX(math.cos(pv * math.pi * 0.7) * 0.15),
                              child: Container(
                                width: 60, 
                                height: 60,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      pureWhite.withOpacity(0.35 + pulse * 0.1), 
                                      pureWhite.withOpacity(0.15)
                                    ]
                                  ),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(color: pureWhite.withOpacity(0.4), blurRadius: 20, offset: Offset(-4, -4)),
                                    BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20, offset: Offset(4, 4)),
                                  ],
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Transform.scale(
                                      scale: 1.0 + math.sin(pulse * math.pi) * 0.1,
                                      child: Icon(Icons.notifications, color: pureWhite, size: 30),
                                    ),
                                    if (unreadCount > 0)
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Transform.scale(
                                          scale: 1.0 + pulse * 0.2,
                                          child: Container(
                                            padding: EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: red,
                                              shape: BoxShape.circle,
                                              border: Border.all(color: pureWhite, width: 2),
                                              boxShadow: [
                                                BoxShadow(color: red.withOpacity(0.6), blurRadius: 12),
                                              ],
                                            ),
                                            child: Text(
                                              unreadCount > 9 ? '9+' : '$unreadCount',
                                              style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w900, color: pureWhite),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  // Title with ShaderMask
                                  ShaderMask(
                                    shaderCallback: (bounds) => LinearGradient(
                                      colors: [
                                        pureWhite,
                                        Color.lerp(pureWhite, accentGold, math.sin(wh * math.pi * 2) * 0.3)!,
                                        pureWhite,
                                      ],
                                      stops: [0.0, 0.5 + math.sin(wh * math.pi) * 0.3, 1.0],
                                    ).createShader(bounds),
                                    child: Text(
                                      'NOTIFICATIONS', 
                                      style: GoogleFonts.inter(
                                        fontSize: 22, 
                                        fontWeight: FontWeight.w900, 
                                        color: pureWhite, 
                                        letterSpacing: 2.0,
                                        shadows: [
                                          Shadow(color: Colors.black.withOpacity(0.3), blurRadius: 8, offset: Offset(2, 2)),
                                        ],
                                      )
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  // Subtitle with pulse
                                  Opacity(
                                    opacity: 0.85 + pulse * 0.15,
                                    child: Text(
                                      '${notifications.length} alerts • $unreadCount unread', 
                                      style: GoogleFonts.inter(
                                        fontSize: 12, 
                                        fontWeight: FontWeight.w600,
                                        color: pureWhite.withOpacity(0.95),
                                        letterSpacing: 0.5,
                                      )
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Mark all as read button
                            if (unreadCount > 0)
                              InkWell(
                                onTap: () {
                                  final allIds = notifications.map((n) => n['id'] as int).toSet();
                                  readNotifs.value = allIds;
                                },
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [accentGold.withOpacity(0.9), accentGold],
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: [
                                      BoxShadow(color: accentGold.withOpacity(0.5), blurRadius: 12),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.done_all, size: 16, color: navyBlue),
                                      SizedBox(width: 6),
                                      Text('Read All', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w800, color: navyBlue)),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
              ),
            
            // Notifications List with Parallax Carousel
            Expanded(
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1.5), // MUCH MORE DRAMATIC - was 0.3
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: slideController,
                  curve: Curves.elasticOut, // CHANGED to bouncy curve
                )),
                child: notifications.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.notifications_off, size: 80, color: textDark.withOpacity(0.3)),
                          SizedBox(height: 16),
                          Text('No notifications', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w700, color: textDark.withOpacity(0.6))),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: notifications.length,
                      padding: const EdgeInsets.all(20),
                      itemBuilder: (ctx, idx) {
                        final notif = notifications[idx];
                        final id = notif['id'] as int;
                        final isRead = readNotifs.value.contains(id);
                        final isExpanded = expandedIdx.value == idx;
                        final isHovered = hoveredIdx.value == idx;
                        final priority = notif['priority'] as String;
                        
                        return AnimatedBuilder(
                          animation: Listenable.merge([carouselCtrl, pulseCtrl, wormholeCtrl]),
                          builder: (_, __) {
                            final cv = carouselCtrl.value;
                            final pulse = pulseCtrl.value;
                            
                            // Parallax offset
                            final parallaxOffset = math.sin((idx * 0.3) + (cv * math.pi)) * 3;
                            
                            // Depth of field scale
                            final depthScale = isHovered ? 1.02 : (1.0 + math.sin((idx * 0.2) + (cv * math.pi * 0.5)) * 0.005);
                            
                            return MouseRegion(
                              onEnter: (_) => hoveredIdx.value = idx,
                              onExit: (_) => hoveredIdx.value = null,
                              child: Transform.translate(
                                offset: Offset(parallaxOffset, 0),
                                child: Transform.scale(
                                  scale: depthScale,
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      // Faint background for read, bright for unread
                                      color: isRead ? lightGrey.withOpacity(0.5) : lightGrey,
                                      borderRadius: BorderRadius.circular(24),
                                      boxShadow: [
                                        BoxShadow(color: Colors.white.withOpacity(0.9), blurRadius: isHovered ? 18 : 12, offset: Offset(-6, -6)),
                                        BoxShadow(color: Colors.black.withOpacity(isHovered ? 0.15 : (isRead ? 0.05 : 0.1)), blurRadius: isHovered ? 18 : 12, offset: Offset(6, 6)),
                                        if (!isRead) BoxShadow(color: (notif['color'] as Color).withOpacity(0.15 + pulse * 0.1), blurRadius: 25),
                                        if (priority == 'urgent') BoxShadow(color: red.withOpacity(0.3), blurRadius: 30, spreadRadius: 2),
                                      ],
                                    ),
                                    child: Container(
                                      margin: EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        // Bright background indicator for unread
                                        color: isRead ? pureWhite.withOpacity(0.4) : pureWhite,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(20),
                                          splashColor: (notif['color'] as Color).withOpacity(0.1),
                                          onTap: () {
                                            // Mark as read
                                            final newRead = Set<int>.from(readNotifs.value);
                                            newRead.add(id);
                                            readNotifs.value = newRead;
                                            
                                            // Toggle expanded
                                            expandedIdx.value = isExpanded ? null : idx;
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.all(18),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    // Animated Icon with Progress Ring
                                                    Stack(
                                                      alignment: Alignment.center,
                                                      children: [
                                                        if (!isRead)
                                                          CustomPaint(
                                                            size: Size(56, 56),
                                                            painter: _ProgressRingPainter(
                                                              progress: 0.75 + pulse * 0.15,
                                                              primaryColor: notif['color'] as Color,
                                                              accentColor: accentGold,
                                                              strokeWidth: 2.5,
                                                            ),
                                                          ),
                                                        Container(
                                                          width: 48,
                                                          height: 48,
                                                          decoration: BoxDecoration(
                                                            gradient: LinearGradient(
                                                              colors: [
                                                                (notif['color'] as Color).withOpacity(isRead ? 0.1 : 0.2),
                                                                (notif['color'] as Color).withOpacity(isRead ? 0.05 : 0.1),
                                                              ],
                                                            ),
                                                            shape: BoxShape.circle,
                                                            boxShadow: !isRead
                                                                ? [
                                                                    BoxShadow(
                                                                      color: (notif['color'] as Color).withOpacity(0.3),
                                                                      blurRadius: 12,
                                                                    )
                                                                  ]
                                                                : null,
                                                          ),
                                                          child: Transform.scale(
                                                            scale: !isRead ? 1.0 + pulse * 0.05 : 1.0,
                                                            child: Icon(
                                                              notif['icon'] as IconData,
                                                              color: (notif['color'] as Color).withOpacity(isRead ? 0.6 : 1.0),
                                                              size: 24,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(width: 14),
                                                    // Title and Time
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Row(
                                                            children: [
                                                              if (!isRead)
                                                                Container(
                                                                  width: 8,
                                                                  height: 8,
                                                                  margin: EdgeInsets.only(right: 8),
                                                                  decoration: BoxDecoration(
                                                                    color: notif['color'] as Color,
                                                                    shape: BoxShape.circle,
                                                                    boxShadow: [
                                                                      BoxShadow(
                                                                        color: (notif['color'] as Color).withOpacity(0.5),
                                                                        blurRadius: 8,
                                                                        spreadRadius: 1,
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              Expanded(
                                                                child: Text(
                                                                  notif['title'] as String,
                                                                  style: GoogleFonts.inter(
                                                                    // Bold title for unread
                                                                    fontSize: isRead ? 15 : 16,
                                                                    fontWeight: isRead ? FontWeight.w600 : FontWeight.w800,
                                                                    color: isRead ? textDark.withOpacity(0.6) : navyBlue,
                                                                    letterSpacing: 0.3,
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          SizedBox(height: 6),
                                                          Row(
                                                            children: [
                                                              Icon(Icons.access_time, size: 12, color: textDark.withOpacity(isRead ? 0.4 : 0.5)),
                                                              SizedBox(width: 4),
                                                              Text(
                                                                notif['time'] as String,
                                                                style: GoogleFonts.inter(
                                                                  fontSize: 12,
                                                                  color: textDark.withOpacity(isRead ? 0.5 : 0.6),
                                                                  fontWeight: FontWeight.w600,
                                                                ),
                                                              ),
                                                              if (priority == 'urgent') ...[
                                                                SizedBox(width: 8),
                                                                Transform.scale(
                                                                  scale: 1.0 + pulse * 0.08,
                                                                  child: Container(
                                                                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                                    decoration: BoxDecoration(
                                                                      color: red,
                                                                      borderRadius: BorderRadius.circular(8),
                                                                      boxShadow: [
                                                                        BoxShadow(color: red.withOpacity(0.4), blurRadius: 8),
                                                                      ],
                                                                    ),
                                                                    child: Text(
                                                                      'URGENT',
                                                                      style: GoogleFonts.inter(
                                                                        fontSize: 9,
                                                                        fontWeight: FontWeight.w900,
                                                                        color: pureWhite,
                                                                        letterSpacing: 0.5,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    // Expand icon
                                                    Transform.rotate(
                                                      angle: isExpanded ? math.pi : 0,
                                                      child: Icon(
                                                        Icons.keyboard_arrow_down,
                                                        color: (notif['color'] as Color).withOpacity(isRead ? 0.5 : 1.0),
                                                        size: 28,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                // Expandable message with Cubic Transition
                                                AnimatedCrossFade(
                                                  firstChild: SizedBox.shrink(),
                                                  secondChild: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      const SizedBox(height: 14),
                                                      Container(
                                                        padding: EdgeInsets.all(14),
                                                        decoration: BoxDecoration(
                                                          gradient: LinearGradient(
                                                            colors: [
                                                              (notif['color'] as Color).withOpacity(0.05),
                                                              (notif['color'] as Color).withOpacity(0.02),
                                                            ],
                                                          ),
                                                          borderRadius: BorderRadius.circular(14),
                                                          border: Border.all(
                                                            color: (notif['color'] as Color).withOpacity(0.2),
                                                            width: 1.5,
                                                          ),
                                                        ),
                                                        child: Text(
                                                          notif['message'] as String,
                                                          style: GoogleFonts.inter(
                                                            fontSize: 13,
                                                            height: 1.6,
                                                            color: textDark.withOpacity(isRead ? 0.6 : 0.8),
                                                            fontWeight: FontWeight.w500,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  crossFadeState: isExpanded
                                                      ? CrossFadeState.showSecond
                                                      : CrossFadeState.showFirst,
                                                  duration: Duration(milliseconds: 300),
                                                  sizeCurve: Curves.easeInOutCubic,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}

// Wormhole Background Painter for Notifications
class _NotificationWormholePainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color accentColor;

  _NotificationWormholePainter(this.progress, this.primaryColor, this.accentColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final center = Offset(size.width * 0.85, size.height * 0.3);
    
    // Draw radiating notification waves
    for (int i = 0; i < 5; i++) {
      final angle = (i / 5) * 2 * math.pi + progress * math.pi * 2;
      final radius = 30 + i * 15 + math.sin(progress * math.pi + i) * 8;
      
      paint.color = Color.lerp(primaryColor, accentColor, (i / 5))!.withOpacity(0.12 - i * 0.02);
      canvas.drawCircle(center, radius, paint);
    }
    
    // Draw bell shape waves
    for (int i = 0; i < 3; i++) {
      final waveRadius = 20 + i * 12 + math.sin(progress * math.pi * 3) * 5;
      paint.color = accentColor.withOpacity(0.08 - i * 0.02);
      
      final path = Path();
      path.addArc(
        Rect.fromCircle(center: center, radius: waveRadius),
        -math.pi * 0.7,
        math.pi * 1.4,
      );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_NotificationWormholePainter oldDelegate) => true;
}

// Progress Ring Painter
class _ProgressRingPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color accentColor;
  final double strokeWidth;

  _ProgressRingPainter({
    required this.progress,
    required this.primaryColor,
    required this.accentColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    
    // Background circle
    final bgPaint = Paint()
      ..color = primaryColor.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    
    canvas.drawCircle(center, radius, bgPaint);
    
    // Progress arc with gradient
    final rect = Rect.fromCircle(center: center, radius: radius);
    final gradient = SweepGradient(
      colors: [primaryColor, accentColor, primaryColor],
      stops: [0.0, 0.5, 1.0],
    );
    
    final progressPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_ProgressRingPainter oldDelegate) => 
      progress != oldDelegate.progress;
}

