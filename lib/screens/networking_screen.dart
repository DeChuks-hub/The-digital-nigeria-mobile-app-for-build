import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import 'dart:ui';
import '../widgets/fixed_bottom_nav.dart';

/// 🚀 Digital Nigeria 2025 - Ultra Animated Networking Screen
class NetworkingScreen extends HookWidget {
  const NetworkingScreen({Key? key}) : super(key: key);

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
    final searchCtrl = useTextEditingController();
    final searchQuery = useState('');
    final selectedFilter = useState<String>('All Interests');
    final connections = useState<Map<String, String>>({});
    final hoveredIdx = useState<int?>(null);
    final expanded = useState<Set<String>>({});
    
    // Mock attendee data
    final attendees = useMemoized(() => [
      {'id': 'a1', 'name': 'Dr. Amina Ibrahim', 'company': 'Federal Ministry', 'position': 'Director', 'tier': 'VIP', 'interests': ['AI', 'Digital Policy', 'e-Gov'], 'isVisible': true, 'bio': 'Leading digital transformation initiatives'},
      {'id': 'a2', 'name': 'John Okafor', 'company': 'PayStack Nigeria', 'position': 'CIO', 'tier': 'Delegate', 'interests': ['Fintech', 'Web3'], 'isVisible': true, 'bio': 'Fintech pioneer'},
      {'id': 'a3', 'name': 'Sarah Williams', 'company': 'CyberSecure Africa', 'position': 'VP Security', 'tier': 'Delegate', 'interests': ['Cybersecurity', 'AI'], 'isVisible': true, 'bio': 'Security expert'},
      {'id': 'a4', 'name': 'Eng. Chidi Okonkwo', 'company': 'Smart Cities Ltd', 'position': 'CTO', 'tier': 'VIP', 'interests': ['IoT', 'Smart Cities'], 'isVisible': true, 'bio': 'Smart cities innovator'},
      {'id': 'a5', 'name': 'Mrs. Fatima Yusuf', 'company': 'e-Gov Services', 'position': 'CEO', 'tier': 'Delegate', 'interests': ['e-Gov', 'Innovation'], 'isVisible': true, 'bio': 'E-governance expert'},
    ]);
    
    final filters = ['All Interests', 'AI', 'Blockchain', 'Web3', 'Fintech', 'Cybersecurity', 'e-Gov', 'IoT', 'Smart Cities', 'Innovation'];
    
    // Filter logic
    final filtered = useMemoized(() {
      var list = attendees.where((a) => a['isVisible'] == true).toList();
      if (searchQuery.value.isNotEmpty) {
        final q = searchQuery.value.toLowerCase();
        list = list.where((a) => (a['name'] as String).toLowerCase().contains(q) || 
                                   (a['company'] as String).toLowerCase().contains(q)).toList();
      }
      if (selectedFilter.value != 'All Interests') {
        list = list.where((a) => (a['interests'] as List).contains(selectedFilter.value)).toList();
      }
      return list;
    }, [searchQuery.value, selectedFilter.value]);
    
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
                  height: 140,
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
                    painter: _NetworkWormholePainter(wh, primaryGreen, accentGold),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 0.5, sigmaY: 0.5),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            // 3D Animated Icon with Depth
                            Transform(
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.001)
                                ..rotateY(math.sin(pv * math.pi) * 0.3)
                                ..rotateX(math.cos(pv * math.pi * 0.7) * 0.15),
                              child: Container(
                                width: 70, 
                                height: 70,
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
                                child: Transform.scale(
                                  scale: 1.0 + math.sin(pulse * math.pi) * 0.1,
                                  child: Icon(Icons.connect_without_contact, color: pureWhite, size: 35),
                                ),
                              ),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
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
                                      'NETWORKING HUB', 
                                      style: GoogleFonts.inter(
                                        fontSize: 30, 
                                        fontWeight: FontWeight.w900, 
                                        color: pureWhite, 
                                        letterSpacing: 2.5,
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
                                      'Connect with ${filtered.length} professionals', 
                                      style: GoogleFonts.inter(
                                        fontSize: 15, 
                                        fontWeight: FontWeight.w600,
                                        color: pureWhite.withOpacity(0.95),
                                        letterSpacing: 0.5,
                                      )
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  // Live indicator badge
                                  Transform.scale(
                                    scale: 1.0 + math.sin(pulse * math.pi) * 0.08,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: accentGold,
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(color: accentGold.withOpacity(0.6), blurRadius: 12, spreadRadius: 1),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 6, height: 6,
                                            decoration: BoxDecoration(
                                              color: pureWhite,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          SizedBox(width: 6),
                                          Text('LIVE', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w900, color: navyBlue)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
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
            
            // Enhanced Search & Filter with Neumorphic Design
            SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(-2.0, 0), // MUCH MORE DRAMATIC - was -0.5
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: slideController,
                curve: Curves.elasticOut, // CHANGED to bouncy curve
              )),
              child: AnimatedBuilder(
                animation: pulseCtrl,
                builder: (_, __) {
                final pulse = pulseCtrl.value;
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Neumorphic Search Bar
                      Container(
                        decoration: BoxDecoration(
                          color: lightGrey,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(color: Colors.white.withOpacity(0.9), blurRadius: 15, offset: Offset(-6, -6)),
                            BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 15, offset: Offset(6, 6)),
                            BoxShadow(color: primaryGreen.withOpacity(0.1 + pulse * 0.1), blurRadius: 25),
                          ],
                        ),
                        child: Container(
                          margin: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: pureWhite,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: TextField(
                            controller: searchCtrl,
                            onChanged: (v) => searchQuery.value = v,
                            style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
                            decoration: InputDecoration(
                              hintText: 'Search by name or company...',
                              hintStyle: GoogleFonts.inter(color: textDark.withOpacity(0.5)),
                              prefixIcon: Transform.scale(
                                scale: 1.0 + pulse * 0.05,
                                child: Icon(Icons.search, color: primaryGreen, size: 24),
                              ),
                              suffixIcon: searchQuery.value.isNotEmpty 
                                ? IconButton(
                                    icon: Icon(Icons.clear, color: textDark.withOpacity(0.6)), 
                                    onPressed: () {
                                      searchCtrl.clear(); 
                                      searchQuery.value = '';
                                    }
                                  ) 
                                : null,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20), 
                                borderSide: BorderSide.none
                              ),
                              contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      // Neumorphic Filter Dropdown
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                        decoration: BoxDecoration(
                          color: lightGrey,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(color: Colors.white.withOpacity(0.9), blurRadius: 12, offset: Offset(-5, -5)),
                            BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 12, offset: Offset(5, 5)),
                          ],
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: pureWhite,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Transform.scale(
                                scale: 1.0 + pulse * 0.05,
                                child: Container(
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [primaryGreen.withOpacity(0.2), primaryGreen.withOpacity(0.1)],
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.filter_list, color: primaryGreen, size: 20),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Text('Filter:', style: GoogleFonts.inter(fontWeight: FontWeight.w800, color: textDark, fontSize: 15)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DropdownButton<String>(
                                  value: selectedFilter.value,
                                  isExpanded: true,
                                  underline: SizedBox(),
                                  style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: primaryGreen, fontSize: 14),
                                  items: filters.map((f) => DropdownMenuItem(
                                    value: f, 
                                    child: Text(f, style: GoogleFonts.inter(fontWeight: FontWeight.w600))
                                  )).toList(),
                                  onChanged: (v) => selectedFilter.value = v ?? 'All Interests',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            ),
            
            // Ultra-Animated Attendee Carousel
            Expanded(
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1.5), // MUCH MORE DRAMATIC - was 0.3
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: slideController,
                  curve: Curves.elasticOut, // CHANGED to bouncy curve
                )),
                child: filtered.isEmpty
                  ? Center(child: Text('No attendees found', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w700)))
                  : ListView.builder(
                      itemCount: filtered.length,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemBuilder: (ctx, idx) {
                        final att = filtered[idx];
                        final id = att['id'] as String;
                        final state = connections.value[id] ?? 'None';
                        final isExp = expanded.value.contains(id);
                        final isHovered = hoveredIdx.value == idx;
                        
                        return AnimatedBuilder(
                          animation: Listenable.merge([carouselCtrl, pulseCtrl, wormholeCtrl]),
                          builder: (_, __) {
                            final cv = carouselCtrl.value;
                            final pulse = pulseCtrl.value;
                            final wh = wormholeCtrl.value;
                            
                            // Parallax offset for carousel effect
                            final parallaxOffset = math.sin((idx * 0.3) + (cv * math.pi)) * 3;
                            
                            // Depth of field scale
                            final depthScale = isHovered ? 1.03 : (1.0 + math.sin((idx * 0.2) + (cv * math.pi * 0.5)) * 0.01);
                            
                            return MouseRegion(
                              onEnter: (_) => hoveredIdx.value = idx,
                              onExit: (_) => hoveredIdx.value = null,
                              child: Transform.translate(
                                offset: Offset(parallaxOffset, 0),
                                child: Transform.scale(
                                  scale: depthScale,
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 22),
                                    decoration: BoxDecoration(
                                      color: lightGrey,
                                      borderRadius: BorderRadius.circular(28),
                                      boxShadow: [
                                        BoxShadow(color: Colors.white.withOpacity(0.95), blurRadius: isHovered ? 20 : 15, offset: Offset(-8, -8)),
                                        BoxShadow(color: Colors.black.withOpacity(isHovered ? 0.18 : 0.12), blurRadius: isHovered ? 20 : 15, offset: Offset(8, 8)),
                                        BoxShadow(color: primaryGreen.withOpacity(0.12 + pulse * 0.08), blurRadius: 30),
                                        if (isHovered) BoxShadow(color: accentGold.withOpacity(0.25), blurRadius: 35, spreadRadius: 2),
                                      ],
                                    ),
                                    child: Container(
                                      margin: EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: pureWhite,
                                        borderRadius: BorderRadius.circular(22),
                                      ),
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(22),
                                          splashColor: primaryGreen.withOpacity(0.1),
                                          highlightColor: primaryGreen.withOpacity(0.05),
                                          onTap: () {
                                            final newExp = Set<String>.from(expanded.value);
                                            newExp.contains(id) ? newExp.remove(id) : newExp.add(id);
                                            expanded.value = newExp;
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.all(20),
                                            child: Column(
                                              children: [
                                                Row(
                                                  children: [
                                                    // Profile with Progress Ring
                                                    Stack(
                                                      alignment: Alignment.center,
                                                      children: [
                                                        // Animated Progress Ring
                                                        CustomPaint(
                                                          size: Size(82, 82),
                                                          painter: _ProgressRingPainter(
                                                            progress: 0.7 + pulse * 0.15,
                                                            primaryColor: primaryGreen,
                                                            accentColor: accentGold,
                                                            strokeWidth: 3.5,
                                                          ),
                                                        ),
                                                        // Profile Circle
                                                        Container(
                                                          width: 72, 
                                                          height: 72,
                                                          decoration: BoxDecoration(
                                                            shape: BoxShape.circle,
                                                            gradient: LinearGradient(
                                                              colors: [primaryGreen.withOpacity(0.25), primaryGreen.withOpacity(0.15)],
                                                            ),
                                                            boxShadow: [
                                                              BoxShadow(color: primaryGreen.withOpacity(0.3), blurRadius: 12),
                                                            ],
                                                          ),
                                                          child: Icon(Icons.person, size: 38, color: primaryGreen),
                                                        ),
                                                        // Tier Badge
                                                        Positioned(
                                                          bottom: 0, 
                                                          right: 0,
                                                          child: Transform.scale(
                                                            scale: 1.0 + pulse * 0.06,
                                                            child: Container(
                                                              padding: EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                                                              decoration: BoxDecoration(
                                                                gradient: LinearGradient(
                                                                  colors: att['tier'] == 'VIP' 
                                                                    ? [accentGold, Color(0xFFFFD700)]
                                                                    : [primaryGreen, darkGreen],
                                                                ),
                                                                borderRadius: BorderRadius.circular(10),
                                                                border: Border.all(color: pureWhite, width: 2),
                                                                boxShadow: [
                                                                  BoxShadow(
                                                                    color: (att['tier'] == 'VIP' ? accentGold : primaryGreen).withOpacity(0.5),
                                                                    blurRadius: 8,
                                                                    spreadRadius: 1,
                                                                  ),
                                                                ],
                                                              ),
                                                              child: Text(
                                                                att['tier'] as String, 
                                                                style: GoogleFonts.inter(
                                                                  fontSize: 10, 
                                                                  fontWeight: FontWeight.w900, 
                                                                  color: pureWhite,
                                                                  letterSpacing: 0.5,
                                                                )
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(width: 18),
                                                    // Info Section
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            att['name'] as String, 
                                                            style: GoogleFonts.inter(
                                                              fontSize: 17, 
                                                              fontWeight: FontWeight.w800, 
                                                              color: navyBlue,
                                                              letterSpacing: 0.3,
                                                            )
                                                          ),
                                                          SizedBox(height: 4),
                                                          Text(
                                                            att['position'] as String, 
                                                            style: GoogleFonts.inter(
                                                              fontSize: 14, 
                                                              fontWeight: FontWeight.w700, 
                                                              color: primaryGreen
                                                            )
                                                          ),
                                                          SizedBox(height: 6),
                                                          Row(
                                                            children: [
                                                              Icon(Icons.business, size: 13, color: textDark.withOpacity(0.6)), 
                                                              SizedBox(width: 5), 
                                                              Expanded(
                                                                child: Text(
                                                                  att['company'] as String, 
                                                                  style: GoogleFonts.inter(
                                                                    fontSize: 12, 
                                                                    color: textDark.withOpacity(0.7),
                                                                    fontWeight: FontWeight.w600,
                                                                  )
                                                                )
                                                              )
                                                            ]
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    // Connect Button with State
                                                    state == 'Pending'
                                                        ? Container(
                                                            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                                            decoration: BoxDecoration(
                                                              gradient: LinearGradient(
                                                                colors: [Colors.orange.withOpacity(0.2), Colors.orange.withOpacity(0.15)],
                                                              ),
                                                              borderRadius: BorderRadius.circular(14), 
                                                              border: Border.all(color: Colors.orange, width: 2.5),
                                                              boxShadow: [
                                                                BoxShadow(color: Colors.orange.withOpacity(0.3), blurRadius: 12),
                                                              ],
                                                            ),
                                                            child: Row(
                                                              mainAxisSize: MainAxisSize.min,
                                                              children: [
                                                                Icon(Icons.schedule, size: 16, color: Colors.orange),
                                                                SizedBox(width: 6),
                                                                Text('Pending', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.orange)),
                                                              ],
                                                            ),
                                                          )
                                                        : Transform.scale(
                                                            scale: isHovered ? 1.05 : 1.0,
                                                            child: ElevatedButton.icon(
                                                              onPressed: () {
                                                                final newConn = Map<String, String>.from(connections.value);
                                                                newConn[id] = 'Pending';
                                                                connections.value = newConn;
                                                                ScaffoldMessenger.of(context).showSnackBar(
                                                                  SnackBar(
                                                                    content: Text('Connection request sent to ${att['name']}!'),
                                                                    backgroundColor: primaryGreen,
                                                                    behavior: SnackBarBehavior.floating,
                                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                                                  )
                                                                );
                                                              },
                                                              icon: Icon(Icons.person_add, size: 18),
                                                              label: Text('Connect', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13)),
                                                              style: ElevatedButton.styleFrom(
                                                                backgroundColor: primaryGreen, 
                                                                foregroundColor: pureWhite,
                                                                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                                                elevation: isHovered ? 8 : 4,
                                                                shadowColor: primaryGreen.withOpacity(0.5),
                                                              ),
                                                            ),
                                                          ),
                                                  ],
                                                ),
                                                const SizedBox(height: 14),
                                                // Interest Tags with enhanced styling
                                                Wrap(
                                                  spacing: 10,
                                                  runSpacing: 8,
                                                  children: (att['interests'] as List).map((i) {
                                                    final tagColor = _getInterestColor(i as String, primaryGreen, accentGold);
                                                    return Container(
                                                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                                      decoration: BoxDecoration(
                                                        gradient: LinearGradient(
                                                          colors: [tagColor.withOpacity(0.2), tagColor.withOpacity(0.1)],
                                                        ),
                                                        borderRadius: BorderRadius.circular(18),
                                                        border: Border.all(color: tagColor.withOpacity(0.6), width: 1.8),
                                                        boxShadow: [
                                                          BoxShadow(color: tagColor.withOpacity(0.15), blurRadius: 8),
                                                        ],
                                                      ),
                                                      child: Text(
                                                        i, 
                                                        style: GoogleFonts.inter(
                                                          fontSize: 11, 
                                                          fontWeight: FontWeight.w800, 
                                                          color: tagColor,
                                                          letterSpacing: 0.3,
                                                        )
                                                      ),
                                                    );
                                                  }).toList(),
                                                ),
                                                // Expandable Bio with Wormhole Transition
                                                AnimatedCrossFade(
                                                  firstChild: SizedBox.shrink(),
                                                  secondChild: Column(
                                                    children: [
                                                      const SizedBox(height: 16),
                                                      Transform.scale(
                                                        scale: 0.98 + math.sin(wh * math.pi) * 0.01,
                                                        child: Container(
                                                          padding: EdgeInsets.all(14),
                                                          decoration: BoxDecoration(
                                                            gradient: LinearGradient(
                                                              colors: [lightGrey.withOpacity(0.5), lightGrey],
                                                            ),
                                                            borderRadius: BorderRadius.circular(16),
                                                            border: Border.all(color: primaryGreen.withOpacity(0.2), width: 1.5),
                                                            boxShadow: [
                                                              BoxShadow(color: primaryGreen.withOpacity(0.08), blurRadius: 12),
                                                            ],
                                                          ),
                                                          child: Text(
                                                            att['bio'] as String, 
                                                            style: GoogleFonts.inter(
                                                              fontSize: 13, 
                                                              height: 1.6,
                                                              color: textDark,
                                                              fontWeight: FontWeight.w500,
                                                            )
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  crossFadeState: isExp ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                                                  duration: Duration(milliseconds: 400),
                                                  sizeCurve: Curves.easeInOutCubic,
                                                ),
                                                const SizedBox(height: 10),
                                                // Expand/Collapse Button
                                                InkWell(
                                                  onTap: () {
                                                    final newExp = Set<String>.from(expanded.value);
                                                    newExp.contains(id) ? newExp.remove(id) : newExp.add(id);
                                                    expanded.value = newExp;
                                                  },
                                                  borderRadius: BorderRadius.circular(12),
                                                  child: Container(
                                                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                                                    decoration: BoxDecoration(
                                                      gradient: LinearGradient(
                                                        colors: [primaryGreen.withOpacity(0.08), primaryGreen.withOpacity(0.04)],
                                                      ),
                                                      borderRadius: BorderRadius.circular(12),
                                                    ),
                                                    child: Row(
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          isExp ? Icons.expand_less : Icons.expand_more, 
                                                          color: primaryGreen, 
                                                          size: 22
                                                        ),
                                                        SizedBox(width: 6),
                                                        Text(
                                                          isExp ? 'Show Less' : 'Show More', 
                                                          style: GoogleFonts.inter(
                                                            fontSize: 13, 
                                                            fontWeight: FontWeight.w700, 
                                                            color: primaryGreen
                                                          )
                                                        ),
                                                      ],
                                                    ),
                                                  ),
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
      bottomNavigationBar: FixedBottomNav(currentIndex: 2),
    );
  }
}

// Helper function for interest tag colors
Color _getInterestColor(String interest, Color primaryGreen, Color accentGold) {
  final colorMap = {
    'AI': Color(0xFF2196F3),
    'Web3': Color(0xFF9C27B0),
    'Blockchain': Color(0xFF9C27B0),
    'Fintech': accentGold,
    'Cybersecurity': Color(0xFFF44336),
    'Security': Color(0xFFF44336),
    'e-Gov': primaryGreen,
    'Digital Policy': Color(0xFF00BCD4),
    'IoT': Color(0xFFFF9800),
    'Smart Cities': Color(0xFF4CAF50),
    'Innovation': Color(0xFFE91E63),
  };
  return colorMap[interest] ?? primaryGreen;
}

// Wormhole Background Painter
class _NetworkWormholePainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color accentColor;

  _NetworkWormholePainter(this.progress, this.primaryColor, this.accentColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final center = Offset(size.width * 0.5, size.height * 0.5);
    
    // Draw interconnected network nodes
    for (int i = 0; i < 8; i++) {
      final angle = (i / 8) * 2 * math.pi + progress * math.pi * 2;
      final radius = size.width * 0.15 + math.sin(progress * math.pi + i) * 15;
      
      final x = center.dx + math.cos(angle) * radius;
      final y = center.dy + math.sin(angle) * radius;
      
      paint.color = Color.lerp(primaryColor, accentColor, (i / 8))!.withOpacity(0.15);
      
      // Draw connections
      canvas.drawLine(center, Offset(x, y), paint);
      
      // Draw nodes
      canvas.drawCircle(
        Offset(x, y), 
        3 + math.sin(progress * math.pi * 2 + i) * 1.5, 
        Paint()..color = accentColor.withOpacity(0.3)
      );
    }
    
    // Draw pulsing center
    final centerRadius = 8 + math.sin(progress * math.pi * 2) * 3;
    canvas.drawCircle(
      center,
      centerRadius,
      Paint()
        ..color = primaryColor.withOpacity(0.2)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_NetworkWormholePainter oldDelegate) => true;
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
    
    // Progress arc with gradient effect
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
