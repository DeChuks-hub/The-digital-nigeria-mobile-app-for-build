// lib/screens/speakers_screen.dart
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/prefetch_service.dart';
import '../utils/token_manager.dart'; // ✅ needed for token

/// 🚀 Digital Nigeria 2025 - Ultra Animated Speakers Screen (Dynamic)
/// Loads speakers from local cache first (SharedPreferences key: 'cached_speakers')
/// If cache is empty or on pull-to-refresh, fetches via PrefetchService.fetchSpeakers(token)
/// Normalizes API fields to a UI-friendly map while preserving your UI.

class SpeakersScreen extends HookWidget {
  const SpeakersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Brand colors
    const Color primaryGreen = Color(0xFF00A651);
    const Color darkGreen = Color(0xFF006837);
    const Color accentGold = Color(0xFFFDB913);
    const Color navyBlue = Color(0xFF1A1F3A);
    const Color lightGrey = Color(0xFFF5F5F5);
    const Color pureWhite = Color(0xFFFFFFFF);
    const Color textDark = Color(0xFF2D2D2D);

    // Animation controllers
    final parallaxController = useAnimationController(
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);
    final carouselController = useAnimationController(
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);
    final pulseController = useAnimationController(
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    final wormholeController = useAnimationController(
      duration: const Duration(milliseconds: 4000),
    )..repeat();

    final fadeController = useAnimationController(
      duration: const Duration(milliseconds: 1500),
    );
    final slideController = useAnimationController(
      duration: const Duration(milliseconds: 1200),
    );

    useEffect(() {
      fadeController.forward();
      slideController.forward();
      return null;
    }, []);

    // ---- STATE ----
    final searchController = useTextEditingController();
    final searchQuery = useState('');
    final isDetailOpen = useState(false);
    final hoveredIndex = useState<int?>(null);
    final scrollController = useScrollController();

    final loading = useState(true);
    final errorText = useState<String?>(null);
    final allSpeakers = useState<List<Map<String, dynamic>>>([]);
    final selectedSpeaker = useState<Map<String, dynamic>?>(null);

    // ---------- Helpers ----------
    Map<String, dynamic> _normalizeSpeaker(Map<String, dynamic> raw) {
      // Thunder Client sample shows:
      // firstname, lastname, organisation, postion (typo), bio, photo:{url, thumbnail, ...}
      final first = (raw['firstname'] ?? '').toString().trim();
      final last = (raw['lastname'] ?? '').toString().trim();
      final name = [first, last].where((s) => s.isNotEmpty).join(' ').trim();

      // The API has a typo 'postion'
      final title = (raw['postion'] ?? raw['position'] ?? '').toString();

      final company = (raw['organisation'] ?? raw['organization'] ?? '').toString();

      String photoUrl = '';
      final photo = raw['photo'];
      if (photo is Map) {
        // The API returns full URLs with /storage/app/public/ path
        // We should use the URL as-is since that's what the server provides
        photoUrl = (photo['original_url'] ??
            photo['url'] ??
            photo['preview'] ??
            photo['thumbnail'] ??
            photo['preview_url'] ??
            '')
            .toString();
        
        // If no direct URL, try to build from file_name and id (not model_id)
        if (photoUrl.isEmpty && photo['file_name'] != null && photo['id'] != null) {
          final fileName = photo['file_name'].toString();
          final mediaId = photo['id'].toString();
          photoUrl = 'https://btm.bcommz.com/storage/app/public/$mediaId/$fileName';
        }
      }

      final bio = (raw['bio'] ?? '').toString();

      return <String, dynamic>{
        // Normalize to the keys the UI uses
        'name': name.isEmpty ? '—' : name,
        'title': title,
        'company': company,
        'photo': photoUrl,
        'bio': bio,
        // You can attach the whole raw if needed later
        '_raw': raw,
        // Placeholder; attach real sessions later if your API provides it
        'sessions': const <dynamic>[],
      };
    }

    Future<void> _loadFromCache() async {
      final prefs = await SharedPreferences.getInstance();
      final cachedStr = prefs.getString('cached_speakers');
      if (cachedStr == null || cachedStr.isEmpty) return;

      try {
        final decoded = json.decode(cachedStr);
        final list = (decoded is List) ? decoded : <dynamic>[];
        final normalized = list
            .whereType<Map>() // safety
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        allSpeakers.value = normalized;
        debugPrint('SpeakersScreen: loaded ${normalized.length} from cache.');
      } catch (e) {
        debugPrint('SpeakersScreen: cache parse error: $e');
      }
    }

    Future<void> _saveToCache(List<Map<String, dynamic>> items) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cached_speakers', json.encode(items));
      await prefs.setString('cache_timestamp_speakers', DateTime.now().toIso8601String());
    }

    Future<void> _fetchFromApi({bool silent = false}) async {
      String? token = await TokenManager.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No token found. Please login again.');
      }
      debugPrint('SpeakersScreen: fetching with token: ${token.substring(0, math.min(8, token.length))}… (masked)');
      final rawList = await PrefetchService.fetchSpeakers(token: token);
      debugPrint('SpeakersScreen: received ${rawList.length} items from PrefetchService');
      // API might wrap under "data"
      final list = (rawList is List) ? rawList : <dynamic>[];
      debugPrint('SpeakersScreen: after list check: ${list.length} items');
      final normalized = list
          .whereType<Map>() // ensure only objects
          .map((m) => _normalizeSpeaker(Map<String, dynamic>.from(m)))
          .toList();

      debugPrint('SpeakersScreen: normalized ${normalized.length} speakers');
      allSpeakers.value = normalized;
      await _saveToCache(normalized);
      if (!silent) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Speakers updated')),
        );
      }
      debugPrint('SpeakersScreen: fetched ${normalized.length} speakers from API.');
    }

    // Initial load: cache → api (if needed)
    useEffect(() {
      () async {
        try {
          await _loadFromCache();
          if (allSpeakers.value.isEmpty) {
            await _fetchFromApi(silent: true);
          }
        } catch (e) {
          errorText.value = 'Failed to load speakers: $e';
        } finally {
          loading.value = false;
        }
      }();
      return null;
    }, []);

    // ---- UI helpers / computed lists ----
    String _nameOf(Map<String, dynamic> s) => (s['name'] ?? '').toString();
    String _titleOf(Map<String, dynamic> s) => (s['title'] ?? '').toString();
    String _companyOf(Map<String, dynamic> s) => (s['company'] ?? '').toString();
    String _photoOf(Map<String, dynamic> s) {
      final p = (s['photo'] ?? '').toString();
      return p.isEmpty ? 'https://via.placeholder.com/300x300.png?text=Speaker' : p;
    }

    String _bioOf(Map<String, dynamic> s) => (s['bio'] ?? '').toString();
    List<dynamic> _sessionsOf(Map<String, dynamic> s) =>
        (s['sessions'] is List) ? (s['sessions'] as List) : const [];

    // Filter by search
    final filteredSpeakers = useMemoized(() {
      if (searchQuery.value.trim().isEmpty) return allSpeakers.value;

      final q = searchQuery.value.toLowerCase();
      return allSpeakers.value.where((s) {
        final name = _nameOf(s).toLowerCase();
        final company = _companyOf(s).toLowerCase();
        final title = _titleOf(s).toLowerCase();
        return name.contains(q) || company.contains(q) || title.contains(q);
      }).toList();
    }, [searchQuery.value, allSpeakers.value]);

    // Sort alphabetically by name
    final sortedSpeakers = useMemoized(() {
      final list = List<Map<String, dynamic>>.from(filteredSpeakers);
      list.sort((a, b) => _nameOf(a).compareTo(_nameOf(b)));
      return list;
    }, [filteredSpeakers]);

    return Scaffold(
      backgroundColor: lightGrey,
      body: FadeTransition(
        opacity: fadeController,
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  // Header (unchanged)
                  SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, -1.5),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: slideController,
                      curve: Curves.elasticOut,
                    )),
                    child: AnimatedBuilder(
                      animation: Listenable.merge([parallaxController, pulseController, wormholeController]),
                      builder: (context, _) {
                        final parallaxValue = parallaxController.value;
                        final pulseValue = pulseController.value;
                        final wormholeValue = wormholeController.value;

                        return Container(
                          height: 120,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color.lerp(primaryGreen, darkGreen, parallaxValue * 0.5)!,
                                Color.lerp(primaryGreen, accentGold, math.sin(wormholeValue * math.pi) * 0.15)!,
                                Color.lerp(darkGreen, primaryGreen, parallaxValue * 0.3)!,
                              ],
                              stops: [0.0, 0.5 + parallaxValue * 0.2, 1.0],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: primaryGreen.withOpacity(0.4 + pulseValue * 0.3),
                                blurRadius: 25 + pulseValue * 15,
                                spreadRadius: 3 + pulseValue * 2,
                                offset: Offset(0, 8 + pulseValue * 4),
                              ),
                              BoxShadow(
                                color: accentGold.withOpacity(0.25 * math.sin(wormholeValue * math.pi)),
                                blurRadius: 35,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _WormholePainter(
                                    animationValue: wormholeValue,
                                    pulseValue: pulseValue,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                                child: Row(
                                  children: [
                                    Transform(
                                      transform: Matrix4.identity()
                                        ..setEntry(3, 2, 0.001)
                                        ..rotateY(math.sin(parallaxValue * math.pi) * 0.2)
                                        ..rotateX(math.cos(parallaxValue * math.pi) * 0.1),
                                      alignment: Alignment.center,
                                      child: Transform.scale(
                                        scale: 1.0 + pulseValue * 0.15,
                                        child: Container(
                                          width: 56,
                                          height: 56,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                pureWhite.withOpacity(0.3),
                                                pureWhite.withOpacity(0.15),
                                              ],
                                            ),
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: pureWhite.withOpacity(0.5 + pulseValue * 0.3),
                                                blurRadius: 20 + pulseValue * 10,
                                                spreadRadius: 3 + pulseValue * 2,
                                              ),
                                            ],
                                          ),
                                          child: Icon(
                                            Icons.people_alt,
                                            color: pureWhite,
                                            size: 30,
                                            shadows: [
                                              Shadow(
                                                color: accentGold.withOpacity(0.9),
                                                blurRadius: 12,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 18),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          ShaderMask(
                                            shaderCallback: (bounds) => LinearGradient(
                                              begin: Alignment.centerLeft,
                                              end: Alignment.centerRight,
                                              colors: [
                                                pureWhite,
                                                Color.lerp(pureWhite, accentGold, parallaxValue * 0.7)!,
                                                pureWhite,
                                                pureWhite,
                                              ],
                                              stops: [
                                                0.0,
                                                parallaxValue,
                                                math.min(1.0, parallaxValue + 0.3),
                                                1.0,
                                              ],
                                            ).createShader(bounds),
                                            child: Text(
                                              'KEYNOTE SPEAKERS',
                                              style: GoogleFonts.inter(
                                                fontSize: 28,
                                                fontWeight: FontWeight.w900,
                                                color: pureWhite,
                                                letterSpacing: 2.0,
                                                shadows: [
                                                  Shadow(
                                                    color: primaryGreen.withOpacity(0.9),
                                                    blurRadius: 18,
                                                    offset: const Offset(0, 3),
                                                  ),
                                                  Shadow(
                                                    color: accentGold.withOpacity(0.5 * pulseController.value),
                                                    blurRadius: 25,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Opacity(
                                            opacity: 0.9 + pulseController.value * 0.1,
                                            child: Text(
                                              'Meet the visionaries shaping digital Nigeria',
                                              style: GoogleFonts.inter(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: pureWhite,
                                                letterSpacing: 0.5,
                                                shadows: [
                                                  Shadow(
                                                    color: Colors.black.withOpacity(0.4),
                                                    blurRadius: 10,
                                                    offset: const Offset(0, 2),
                                                  ),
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
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  // Search bar
                  SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(-2.0, 0),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: slideController,
                      curve: Curves.elasticOut,
                    )),
                    child: AnimatedBuilder(
                      animation: pulseController,
                      builder: (context, _) {
                        final pulseValue = pulseController.value;
                        return Container(
                          margin: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: pureWhite,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withOpacity(0.9),
                                blurRadius: 12,
                                spreadRadius: 1,
                                offset: const Offset(-6, -6),
                              ),
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1 + pulseValue * 0.05),
                                blurRadius: 12,
                                spreadRadius: 1,
                                offset: const Offset(6, 6),
                              ),
                              BoxShadow(
                                color: primaryGreen.withOpacity(0.15 + pulseValue * 0.1),
                                blurRadius: 20,
                                spreadRadius: 0,
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: searchController,
                            onChanged: (v) => searchQuery.value = v,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              color: textDark,
                              fontWeight: FontWeight.w500,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search speakers by name, company, or title...',
                              hintStyle: GoogleFonts.inter(
                                color: textDark.withOpacity(0.5),
                                fontSize: 15,
                              ),
                              prefixIcon: Transform.scale(
                                scale: 1.0 + pulseValue * 0.08,
                                child: Icon(
                                  Icons.search,
                                  color: primaryGreen,
                                  size: 26,
                                  shadows: [
                                    Shadow(
                                      color: primaryGreen.withOpacity(0.4),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                              suffixIcon: searchQuery.value.isNotEmpty
                                  ? IconButton(
                                icon: const Icon(Icons.clear, color: Colors.grey),
                                onPressed: () {
                                  searchController.clear();
                                  searchQuery.value = '';
                                },
                              )
                                  : null,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: pureWhite,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Body (loading / error / list)
                  Expanded(
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 1.5),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                        parent: slideController,
                        curve: Curves.elasticOut,
                      )),
                      child: Builder(
                        builder: (_) {
                          if (loading.value) {
                            return const Center(child: CircularProgressIndicator(color: primaryGreen));
                          }
                          if (errorText.value != null) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 24),
                                child: Text(
                                  'Failed to load speakers.\n${errorText.value}',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(fontSize: 14),
                                ),
                              ),
                            );
                          }
                          if (sortedSpeakers.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    size: 80,
                                    color: primaryGreen.withOpacity(0.5 + pulseController.value * 0.2),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    'No speakers found',
                                    style: GoogleFonts.inter(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Try adjusting your search query',
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      color: textDark.withOpacity(0.6),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          return RefreshIndicator(
                            color: primaryGreen,
                            onRefresh: () async {
                              try {
                                loading.value = true;
                                await _fetchFromApi();
                                errorText.value = null;
                              } catch (e) {
                                errorText.value = e.toString();
                              } finally {
                                loading.value = false;
                              }
                            },
                            child: ListView.builder(
                              controller: scrollController,
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              itemCount: sortedSpeakers.length,
                              itemBuilder: (context, index) {
                                final s = sortedSpeakers[index];
                                final isHovered = hoveredIndex.value == index;

                                return AnimatedBuilder(
                                  animation: Listenable.merge([carouselController, pulseController]),
                                  builder: (context, _) {
                                    final carouselValue = carouselController.value;
                                    final pulseValue = pulseController.value;
                                    final parallaxOffset = math.sin((index * 0.3) + (carouselValue * math.pi)) * 3;
                                    final scale = isHovered ? 1.02 : 1.0;

                                    return Transform.translate(
                                      offset: Offset(parallaxOffset, 0),
                                      child: Transform.scale(
                                        scale: scale,
                                        child: MouseRegion(
                                          onEnter: (_) => hoveredIndex.value = index,
                                          onExit: (_) => hoveredIndex.value = null,
                                          child: GestureDetector(
                                            onTap: () {
                                              selectedSpeaker.value = s;
                                              isDetailOpen.value = true;
                                            },
                                            child: Container(
                                              margin: const EdgeInsets.only(bottom: 20),
                                              decoration: BoxDecoration(
                                                color: pureWhite,
                                                borderRadius: BorderRadius.circular(24),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.white.withOpacity(0.9),
                                                    blurRadius: 15,
                                                    spreadRadius: 1,
                                                    offset: const Offset(-8, -8),
                                                  ),
                                                  BoxShadow(
                                                    color: Colors.black.withOpacity(0.12 + (isHovered ? 0.06 : 0)),
                                                    blurRadius: 15,
                                                    spreadRadius: 1,
                                                    offset: const Offset(8, 8),
                                                  ),
                                                  BoxShadow(
                                                    color: primaryGreen.withOpacity(0.15 + pulseValue * 0.1),
                                                    blurRadius: 25,
                                                  ),
                                                ],
                                              ),
                                              child: Material(
                                                color: Colors.transparent,
                                                child: InkWell(
                                                  borderRadius: BorderRadius.circular(24),
                                                  splashColor: primaryGreen.withOpacity(0.2),
                                                  highlightColor: primaryGreen.withOpacity(0.1),
                                                  onTap: () {
                                                    selectedSpeaker.value = s;
                                                    isDetailOpen.value = true;
                                                  },
                                                  child: Padding(
                                                    padding: const EdgeInsets.all(20),
                                                    child: Row(
                                                      children: [
                                                        // Progress ring + photo
                                                        Stack(
                                                          children: [
                                                            SizedBox(
                                                              width: 88,
                                                              height: 88,
                                                              child: CustomPaint(
                                                                painter: _ProgressRingPainter(
                                                                  progress: (index + 1) / sortedSpeakers.length,
                                                                  primaryColor: primaryGreen,
                                                                  accentColor: accentGold,
                                                                  pulseValue: pulseValue,
                                                                ),
                                                              ),
                                                            ),
                                                            Container(
                                                              width: 80,
                                                              height: 80,
                                                              margin: const EdgeInsets.all(4),
                                                              decoration: BoxDecoration(
                                                                shape: BoxShape.circle,
                                                                border: Border.all(color: pureWhite, width: 3),
                                                                boxShadow: [
                                                                  BoxShadow(
                                                                    color: primaryGreen.withOpacity(0.3),
                                                                    blurRadius: 12,
                                                                    spreadRadius: 2,
                                                                  ),
                                                                ],
                                                              ),
                                                              child: ClipOval(
                                                                child: Image.network(
                                                                  _photoOf(s),
                                                                  fit: BoxFit.cover,
                                                                  errorBuilder: (_, __, ___) => Container(
                                                                    color: primaryGreen.withOpacity(0.2),
                                                                    child: const Icon(
                                                                      Icons.person,
                                                                      size: 40,
                                                                      color: primaryGreen,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        const SizedBox(width: 20),

                                                        // Info
                                                        Expanded(
                                                          child: Column(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            children: [
                                                              Text(
                                                                _nameOf(s),
                                                                style: GoogleFonts.inter(
                                                                  fontSize: 18,
                                                                  fontWeight: FontWeight.w800,
                                                                  color: navyBlue,
                                                                  letterSpacing: 0.3,
                                                                ),
                                                              ),
                                                              const SizedBox(height: 6),
                                                              Text(
                                                                _titleOf(s),
                                                                style: GoogleFonts.inter(
                                                                  fontSize: 14,
                                                                  fontWeight: FontWeight.w600,
                                                                  color: primaryGreen,
                                                                ),
                                                              ),
                                                              const SizedBox(height: 4),
                                                              Row(
                                                                children: [
                                                                  Icon(
                                                                    Icons.business,
                                                                    size: 14,
                                                                    color: textDark.withOpacity(0.6),
                                                                  ),
                                                                  const SizedBox(width: 6),
                                                                  Expanded(
                                                                    child: Text(
                                                                      _companyOf(s),
                                                                      style: GoogleFonts.inter(
                                                                        fontSize: 13,
                                                                        color: textDark.withOpacity(0.7),
                                                                      ),
                                                                      maxLines: 1,
                                                                      overflow: TextOverflow.ellipsis,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),

                                                        // Arrow
                                                        Container(
                                                          width: 40,
                                                          height: 40,
                                                          decoration: BoxDecoration(
                                                            gradient: const LinearGradient(
                                                              colors: [primaryGreen, darkGreen],
                                                            ),
                                                            shape: BoxShape.circle,
                                                            boxShadow: [
                                                              BoxShadow(
                                                                color: primaryGreen.withOpacity(0.4),
                                                                blurRadius: 10,
                                                                spreadRadius: 1,
                                                              ),
                                                            ],
                                                          ),
                                                          child: const Icon(
                                                            Icons.arrow_forward_ios,
                                                            color: pureWhite,
                                                            size: 18,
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
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Detail overlay
            if (isDetailOpen.value && selectedSpeaker.value != null)
              GestureDetector(
                onTap: () => isDetailOpen.value = false,
                child: Container(
                  color: Colors.black.withOpacity(0.7),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Center(
                      child: GestureDetector(
                        onTap: () {}, // keep open on content tap
                        child: AnimatedBuilder(
                          animation: wormholeController,
                          builder: (context, _) {
                            final s = selectedSpeaker.value!;
                            final sessions = _sessionsOf(s);

                            return Transform.scale(
                              scale: 0.95 + math.sin(wormholeController.value * math.pi) * 0.02,
                              child: Container(
                                width: math.min(MediaQuery.of(context).size.width * 0.9, 600),
                                constraints: BoxConstraints(
                                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      pureWhite,
                                      Color.lerp(pureWhite, lightGrey, 0.3)!,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(32),
                                  boxShadow: [
                                    BoxShadow(
                                      color: primaryGreen.withOpacity(0.4),
                                      blurRadius: 40,
                                      spreadRadius: 5,
                                    ),
                                    BoxShadow(
                                      color: accentGold.withOpacity(0.3),
                                      blurRadius: 60,
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(32),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Header
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(32),
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [primaryGreen, darkGreen],
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.end,
                                              children: [
                                                IconButton(
                                                  icon: const Icon(Icons.close, color: pureWhite),
                                                  onPressed: () => isDetailOpen.value = false,
                                                ),
                                              ],
                                            ),
                                            Container(
                                              width: 120,
                                              height: 120,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(color: pureWhite, width: 4),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black.withOpacity(0.3),
                                                    blurRadius: 20,
                                                    spreadRadius: 3,
                                                  ),
                                                ],
                                              ),
                                              child: ClipOval(
                                                child: Image.network(
                                                  _photoOf(s),
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) => Container(
                                                    color: pureWhite.withOpacity(0.3),
                                                    child: const Icon(
                                                      Icons.person,
                                                      size: 60,
                                                      color: pureWhite,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 20),
                                            Text(
                                              _nameOf(s),
                                              textAlign: TextAlign.center,
                                              style: GoogleFonts.inter(
                                                fontSize: 26,
                                                fontWeight: FontWeight.w900,
                                                color: pureWhite,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              _titleOf(s),
                                              textAlign: TextAlign.center,
                                              style: GoogleFonts.inter(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: accentGold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              _companyOf(s),
                                              textAlign: TextAlign.center,
                                              style: GoogleFonts.inter(
                                                fontSize: 14,
                                                color: pureWhite.withOpacity(0.9),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      // Content
                                      Expanded(
                                        child: SingleChildScrollView(
                                          padding: const EdgeInsets.all(32),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'BIOGRAPHY',
                                                style: GoogleFonts.inter(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w900,
                                                  color: primaryGreen,
                                                  letterSpacing: 1.5,
                                                ),
                                              ),
                                              const SizedBox(height: 12),
                                              Text(
                                                _bioOf(s).isEmpty ? '—' : _bioOf(s),
                                                style: GoogleFonts.inter(
                                                  fontSize: 15,
                                                  height: 1.8,
                                                  color: textDark,
                                                ),
                                              ),
                                              const SizedBox(height: 32),

                                              Text(
                                                'PRESENTING SESSIONS',
                                                style: GoogleFonts.inter(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w900,
                                                  color: primaryGreen,
                                                  letterSpacing: 1.5,
                                                ),
                                              ),
                                              const SizedBox(height: 16),

                                              if (sessions.isEmpty)
                                                Container(
                                                  padding: const EdgeInsets.all(16),
                                                  decoration: BoxDecoration(
                                                    color: lightGrey,
                                                    borderRadius: BorderRadius.circular(16),
                                                    border: Border.all(
                                                      color: primaryGreen.withOpacity(0.3),
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    'No linked sessions',
                                                    style: GoogleFonts.inter(
                                                      fontSize: 14,
                                                      color: textDark.withOpacity(0.7),
                                                    ),
                                                  ),
                                                )
                                              else
                                                ...sessions.map((sess) {
                                                  final Map<String, dynamic> m = Map<String, dynamic>.from(
                                                    (sess is Map)
                                                        ? sess
                                                        : <String, dynamic>{'title': sess.toString()},
                                                  );
                                                  final title = (m['title'] ?? 'Session').toString();
                                                  final time = (m['time'] ?? 'Time TBA').toString();
                                                  final day = (m['day'] ?? '').toString();

                                                  return Container(
                                                    margin: const EdgeInsets.only(bottom: 12),
                                                    decoration: BoxDecoration(
                                                      color: lightGrey,
                                                      borderRadius: BorderRadius.circular(16),
                                                      border: Border.all(
                                                        color: primaryGreen.withOpacity(0.3),
                                                        width: 1.5,
                                                      ),
                                                    ),
                                                    child: Material(
                                                      color: Colors.transparent,
                                                      child: InkWell(
                                                        borderRadius: BorderRadius.circular(16),
                                                        onTap: () {
                                                          Navigator.pop(context);
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            SnackBar(
                                                              content: Text(
                                                                'Opening session in Agenda...',
                                                                style: GoogleFonts.inter(),
                                                              ),
                                                              backgroundColor: primaryGreen,
                                                            ),
                                                          );
                                                        },
                                                        child: Padding(
                                                          padding: const EdgeInsets.all(16),
                                                          child: Row(
                                                            children: [
                                                              Container(
                                                                width: 48,
                                                                height: 48,
                                                                decoration: BoxDecoration(
                                                                  gradient: const LinearGradient(
                                                                    colors: [primaryGreen, darkGreen],
                                                                  ),
                                                                  borderRadius: BorderRadius.circular(12),
                                                                ),
                                                                child: Center(
                                                                  child: Text(
                                                                    day.isEmpty ? 'D?' : 'D$day',
                                                                    style: GoogleFonts.inter(
                                                                      fontSize: 16,
                                                                      fontWeight: FontWeight.w900,
                                                                      color: pureWhite,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                              const SizedBox(width: 16),
                                                              Expanded(
                                                                child: Column(
                                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                                  children: [
                                                                    Text(
                                                                      title,
                                                                      style: GoogleFonts.inter(
                                                                        fontSize: 14,
                                                                        fontWeight: FontWeight.w700,
                                                                        color: navyBlue,
                                                                      ),
                                                                      maxLines: 2,
                                                                      overflow: TextOverflow.ellipsis,
                                                                    ),
                                                                    const SizedBox(height: 4),
                                                                    Row(
                                                                      children: [
                                                                        Icon(
                                                                          Icons.access_time,
                                                                          size: 12,
                                                                          color: textDark.withOpacity(0.6),
                                                                        ),
                                                                        const SizedBox(width: 4),
                                                                        Text(
                                                                          time,
                                                                          style: GoogleFonts.inter(
                                                                            fontSize: 12,
                                                                            color: textDark.withOpacity(0.7),
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                              const Icon(
                                                                Icons.arrow_forward_ios,
                                                                size: 16,
                                                                color: primaryGreen,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                }).toList(),
                                            ],
                                          ),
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
                    ),
                  ),
                ),
              ),

            // Overlay controlled above
          ],
        ),
      ),
    );
  }
}

/// Custom painter for wormhole effect
class _WormholePainter extends CustomPainter {
  final double animationValue;
  final double pulseValue;

  _WormholePainter({required this.animationValue, required this.pulseValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    final center = Offset(size.width / 2, size.height / 2);

    for (int i = 0; i < 8; i++) {
      final radius = (size.width * 0.6) - (i * 15) + (animationValue * 30);
      final opacity = (0.15 - i * 0.015) * (1 + pulseValue * 0.3);
      paint.color = const Color(0xFFFFFFFF).withOpacity(opacity);

      final path = Path();
      for (double angle = 0; angle < math.pi * 2; angle += 0.1) {
        final spiralRadius = radius + math.sin(angle * 3 + animationValue * math.pi * 2) * 5;
        final x = center.dx + math.cos(angle) * spiralRadius;
        final y = center.dy + math.sin(angle) * spiralRadius;
        if (angle == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_WormholePainter old) =>
      old.animationValue != animationValue || old.pulseValue != pulseValue;
}

/// Custom painter for progress ring around speaker photo
class _ProgressRingPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color accentColor;
  final double pulseValue;

  _ProgressRingPainter({
    required this.progress,
    required this.primaryColor,
    required this.accentColor,
    required this.pulseValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    final bgPaint = Paint()
      ..color = primaryColor.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    canvas.drawCircle(center, radius, bgPaint);

    final progressPaint = Paint()
      ..shader = LinearGradient(colors: [primaryColor, accentColor])
          .createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0 + pulseValue * 1.5
      ..strokeCap = StrokeCap.round;

    final sweepAngle = progress * math.pi * 2;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_ProgressRingPainter old) =>
      old.progress != progress || old.pulseValue != pulseValue;
}
