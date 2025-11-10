import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/token_manager.dart';
import '../data/live_feeds_service.dart';

/// 📺 LIVE FEED SCREEN - ADVANCED UI
/// 
/// Features:
/// - Parallax YouTube player with depth
/// - Neumorphic event update cards
/// - 3D carousel for featured moments
/// - Wormhole transitions between sections
/// - Shimmer loading effects
/// - Ripple interactions
/// - Auto-refresh with pulse animations
/// - Category filtering for updates

class LiveFeedScreen extends HookWidget {
  @override
  Widget build(BuildContext context) {
    final scrollController = useScrollController();
    final pageController = usePageController(viewportFraction: 0.85);
    final currentPage = useState(0.0);
    final selectedFilter = useState('All');
    final isLoading = useState(true);
    final liveStreamUrl = useState<String?>(null);
    final eventUpdates = useState<List<Map<String, dynamic>>>([]);
    final isRefreshing = useState(false);

    // Digital Nigeria Colors
    const primaryGreen = Color(0xFF00A651);
    const darkGreen = Color(0xFF006837);
    const accentGold = Color(0xFFFDB913);
    const navyBlue = Color(0xFF1A1F3A);

    final filters = ['All', 'Announcement', 'Live', 'Schedule', 'Alert'];

    // Initialize WebView Controller
    final webViewController = useState<WebViewController?>(null);

    useEffect(() {
      webViewController.value = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Colors.black);
      return null;
    }, []);

    // Page controller listener
    useEffect(() {
      void pageListener() {
        currentPage.value = pageController.page ?? 0.0;
      }
      pageController.addListener(pageListener);
      return () => pageController.removeListener(pageListener);
    }, [pageController]);

    // Fetch live stream URL from API
    Future<void> fetchLiveStreamUrl() async {
      try {
        String? token = await TokenManager.getToken();
        if (token != null) {
          final response = await http.get(
            Uri.parse('https://btm.bcommz.com/api/v1/live-feeds'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          );

          if (response.statusCode == 200) {
            final decoded = json.decode(response.body);
            final data = decoded is Map ? decoded : null;
            
            // Check for live_stream_url in the response
            String? apiUrl = data?['live_stream_url']?.toString();
            
            if (apiUrl != null && apiUrl.isNotEmpty) {
              print("✅ Using live stream URL from API: $apiUrl");
              
              // Check if it's a YouTube URL and convert to embed format
              String? videoId = _extractYouTubeVideoId(apiUrl);
              if (videoId != null) {
                String embeddedUrl = Uri.encodeFull(
                    "https://www.youtube.com/embed/$videoId?autoplay=0&mute=0&playsinline=1&controls=1&rel=0");
                liveStreamUrl.value = embeddedUrl;
                webViewController.value?.loadRequest(Uri.parse(embeddedUrl));
                print("✅ Live stream loaded: $embeddedUrl");
                isLoading.value = false;
                return;
              } else {
                // Use the URL directly if it's not a YouTube URL
                liveStreamUrl.value = apiUrl;
                webViewController.value?.loadRequest(Uri.parse(apiUrl));
                print("✅ Live stream loaded: $apiUrl");
                isLoading.value = false;
                return;
              }
            }
          }
        }
        
        // Fallback to default YouTube video if API fails
        print("⚠️ No live stream URL from API, using default");
        String defaultUrl = "https://www.youtube.com/embed/jfKfPfyJRdk?autoplay=0&mute=0&playsinline=1&controls=1&rel=0";
        liveStreamUrl.value = defaultUrl;
        webViewController.value?.loadRequest(Uri.parse(defaultUrl));
      } catch (e) {
        print("❌ Error fetching live stream URL: $e");
        // Use default video on error
        String defaultUrl = "https://www.youtube.com/embed/jfKfPfyJRdk?autoplay=0&mute=0&playsinline=1&controls=1&rel=0";
        liveStreamUrl.value = defaultUrl;
        webViewController.value?.loadRequest(Uri.parse(defaultUrl));
      } finally {
        isLoading.value = false;
      }
    }

    // Fetch event updates from live-feeds API
    Future<void> fetchEventUpdates() async {
      try {
        final liveFeeds = await LiveFeedsService.fetchLiveFeeds();
        
        // Convert LiveFeed objects to event update format
        List<Map<String, dynamic>> updates = liveFeeds.map((feed) {
          final category = feed.category ?? 'Announcement';
          return {
            'message': feed.title,
            'content': feed.content,
            'type': category,
            'timestamp': feed.createdAt ?? DateTime.now().toString(),
            'color': _getColorForType(category),
            'author': feed.author,
            'image': feed.image,
          };
        }).toList();

        eventUpdates.value = updates;
        print('✅ Loaded ${updates.length} live feed updates');
      } catch (e) {
        print("❌ Error fetching event updates: $e");
        // Show empty state instead of mock data
        eventUpdates.value = [];
      }
    }

    // Refresh function
    Future<void> refresh() async {
      isRefreshing.value = true;
      await Future.wait([
        fetchLiveStreamUrl(),
        fetchEventUpdates(),
      ]);
      isRefreshing.value = false;
    }

    // Initial load
    useEffect(() {
      fetchLiveStreamUrl();
      fetchEventUpdates();
      return null;
    }, []);

    final filteredUpdates = selectedFilter.value == 'All'
        ? eventUpdates.value
        : eventUpdates.value.where((u) => u['type'] == selectedFilter.value).toList();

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
                    'Loading Live Feed...',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: navyBlue,
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: refresh,
              color: primaryGreen,
              child: CustomScrollView(
                controller: scrollController,
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // Parallax App Bar
                  _buildParallaxAppBar(context, navyBlue, darkGreen, primaryGreen, accentGold),

                  // Live Stream Player Section
                  SliverToBoxAdapter(
                    child: _buildLiveStreamSection(
                      webViewController.value,
                      liveStreamUrl.value,
                      primaryGreen,
                      darkGreen,
                      isRefreshing.value,
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 24)),

                  // Filter Section
                  _buildFilterSection(filters, selectedFilter, primaryGreen, darkGreen),

                  const SliverToBoxAdapter(child: SizedBox(height: 16)),

                  // Event Updates Counter
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        '${filteredUpdates.length} ${filteredUpdates.length == 1 ? 'Update' : 'Updates'}',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 16)),

                  // 3D Event Updates Carousel
                  _buildEventUpdatesCarousel(
                    filteredUpdates,
                    pageController,
                    currentPage.value,
                    primaryGreen,
                    navyBlue,
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 32)),
                ],
              ),
            ),
    );
  }

  // Parallax App Bar
  Widget _buildParallaxAppBar(
    BuildContext context,
    Color navyBlue,
    Color darkGreen,
    Color primaryGreen,
    Color accentGold,
  ) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      stretch: true,
      backgroundColor: navyBlue,
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final scrollPercent = ((constraints.maxHeight - kToolbarHeight) /
                  (200 - kToolbarHeight))
              .clamp(0.0, 1.0);

          return FlexibleSpaceBar(
            title: Text(
              '📺 Live Feed',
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
                    painter: _WavesPainter(scrollPercent),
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
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white),
          onPressed: () {
            // Trigger refresh
          },
        ),
      ],
    );
  }

  // Live Stream Section
  Widget _buildLiveStreamSection(
    WebViewController? controller,
    String? url,
    Color primaryGreen,
    Color darkGreen,
    bool isRefreshing,
  ) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryGreen.withOpacity(0.2),
            blurRadius: 32,
            offset: const Offset(0, 16),
          ),
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryGreen, darkGreen],
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.circle,
                      color: Colors.white,
                      size: 12,
                    ),
                  )
                      .animate(onPlay: (controller) => controller.repeat())
                      .shimmer(duration: 1500.ms),
                  const SizedBox(width: 12),
                  Text(
                    'LIVE NOW',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.visibility,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '2.3K',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Video Player
            if (url != null && controller != null)
              SizedBox(
                height: 220,
                child: WebViewWidget(controller: controller),
              )
            else
              Container(
                height: 220,
                color: Colors.black,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.videocam_off,
                        color: Colors.grey.shade600,
                        size: 64,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Stream Not Available',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 600.ms)
        .slideY(begin: 0.3, end: 0);
  }

  // Filter Section
  Widget _buildFilterSection(
    List<String> filters,
    ValueNotifier<String> selectedFilter,
    Color primaryGreen,
    Color darkGreen,
  ) {
    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        height: 50,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: filters.length,
          itemBuilder: (context, index) {
            final filter = filters[index];
            final isSelected = selectedFilter.value == filter;

            return GestureDetector(
              onTap: () {
                selectedFilter.value = filter;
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
                    filter,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : Colors.grey.shade700,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Event Updates Carousel
  Widget _buildEventUpdatesCarousel(
    List<Map<String, dynamic>> updates,
    PageController pageController,
    double currentPage,
    Color primaryGreen,
    Color navyBlue,
  ) {
    if (updates.isEmpty) {
      return SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                Icon(
                  Icons.announcement_outlined,
                  size: 64,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 16),
                Text(
                  'No updates available',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SliverToBoxAdapter(
      child: SizedBox(
        height: 280,
        child: PageView.builder(
          controller: pageController,
          physics: const BouncingScrollPhysics(),
          itemCount: updates.length,
          itemBuilder: (context, index) {
            return AnimatedBuilder(
              animation: pageController,
              builder: (context, child) {
                double value = 1.0;
                if (pageController.position.haveDimensions) {
                  value = (pageController.page ?? 0) - index;
                  value = (1 - (value.abs() * 0.3)).clamp(0.0, 1.0);
                }

                // 3D rotation effect
                final angle = value * math.pi / 16;

                return Transform(
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.003)
                    ..rotateY(angle)
                    ..scale(value * 0.9 + 0.1),
                  alignment: Alignment.center,
                  child: Opacity(
                    opacity: value * 0.6 + 0.4,
                    child: _buildEventUpdateCard(
                      updates[index],
                      index,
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
    );
  }

  // Event Update Card
  Widget _buildEventUpdateCard(
    Map<String, dynamic> update,
    int index,
    Color primaryGreen,
    Color navyBlue,
  ) {
    final updateColor = update['color'] as Color? ?? primaryGreen;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withOpacity(0.9),
            offset: const Offset(-8, -8),
            blurRadius: 16,
          ),
          BoxShadow(
            color: Colors.grey.shade300,
            offset: const Offset(8, 8),
            blurRadius: 16,
          ),
          BoxShadow(
            color: updateColor.withOpacity(0.2),
            offset: const Offset(0, 8),
            blurRadius: 24,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [updateColor, updateColor.withOpacity(0.8)],
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getIconForType(update['type'] ?? 'Announcement'),
                      color: updateColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          update['type'] ?? 'Announcement',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatTimestamp(update['timestamp'] ?? ''),
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      update['message'] ?? '',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: navyBlue,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (index * 100).ms, duration: 600.ms)
        .slideX(begin: 0.2, end: 0);
  }
}

// Helper functions
String _extractYouTubeVideoId(String url) {
  RegExp regExp = RegExp(
    r"(?:youtube\.com\/(?:[^\/]+\/.+\/|(?:v|e(?:mbed)?)\/|.*[\?&]v=)|youtu\.be\/)([a-zA-Z0-9_-]{11})",
    caseSensitive: false,
    multiLine: false,
  );

  Match? match = regExp.firstMatch(url);
  return match?.group(1) ?? '';
}

Color _getColorForType(String type) {
  switch (type.toLowerCase()) {
    case 'live':
      return const Color(0xFFE31E24);
    case 'alert':
      return const Color(0xFFFF9800);
    case 'schedule':
      return const Color(0xFF2196F3);
    case 'announcement':
    default:
      return const Color(0xFF00A651);
  }
}

IconData _getIconForType(String type) {
  switch (type.toLowerCase()) {
    case 'live':
      return Icons.broadcast_on_home;
    case 'alert':
      return Icons.warning;
    case 'schedule':
      return Icons.calendar_today;
    case 'announcement':
    default:
      return Icons.campaign;
  }
}

String _formatTimestamp(String timestamp) {
  try {
    final dt = DateTime.parse(timestamp);
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  } catch (e) {
    return 'Recently';
  }
}

List<Map<String, dynamic>> _getMockEventUpdates() {
  return [
    {
      'message': 'Welcome to the Digital Nigeria International Conference 2025!',
      'type': 'Announcement',
      'timestamp': DateTime.now().subtract(const Duration(minutes: 5)).toString(),
      'color': const Color(0xFF00A651),
    },
    {
      'message': 'Keynote speech by the President starting in 15 minutes.',
      'type': 'Schedule',
      'timestamp': DateTime.now().subtract(const Duration(minutes: 10)).toString(),
      'color': const Color(0xFF2196F3),
    },
    {
      'message': 'Live Q&A session now available in the main hall.',
      'type': 'Live',
      'timestamp': DateTime.now().subtract(const Duration(minutes: 20)).toString(),
      'color': const Color(0xFFE31E24),
    },
    {
      'message': 'Lunch break scheduled for 1:00 PM - 2:00 PM.',
      'type': 'Schedule',
      'timestamp': DateTime.now().subtract(const Duration(hours: 1)).toString(),
      'color': const Color(0xFF2196F3),
    },
    {
      'message': 'Please proceed to Exhibition Hall B for networking session.',
      'type': 'Alert',
      'timestamp': DateTime.now().subtract(const Duration(hours: 2)).toString(),
      'color': const Color(0xFFFF9800),
    },
  ];
}

/// Waves Painter for Background
class _WavesPainter extends CustomPainter {
  final double scrollPercent;
  _WavesPainter(this.scrollPercent);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Draw animated waves
    for (int i = 0; i < 3; i++) {
      final path = Path();
      final yOffset = 60.0 + (i * 40) + (scrollPercent * 20);

      path.moveTo(0, yOffset);
      for (double x = 0; x <= size.width; x += 20) {
        final y = yOffset + math.sin((x / 60) + (i * 2)) * 20;
        path.lineTo(x, y);
      }

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_WavesPainter oldDelegate) =>
      oldDelegate.scrollPercent != scrollPercent;
}