import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../theme/app_theme.dart';
import '../widgets/premium_components.dart';
import '../utils/token_manager.dart';
import 'package:intl/intl.dart';

class AgendaScreenNew extends StatefulWidget {
  const AgendaScreenNew({Key? key}) : super(key: key);

  @override
  State<AgendaScreenNew> createState() => _AgendaScreenNewState();
}

class _AgendaScreenNewState extends State<AgendaScreenNew> with TickerProviderStateMixin {
  late TabController _tabController;
  Map<String, List<Map<String, dynamic>>> agendaData = {};
  Set<int> favoriteSessionIds = {};
  bool isLoading = true;
  String searchQuery = '';
  String? selectedTrack;

  final List<String> tracks = ['All', 'Plenary', 'Technical', 'Workshop', 'Networking'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadFavorites();
    _loadAgenda();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> savedFavorites = prefs.getStringList("favorite_sessions") ?? [];
    setState(() {
      favoriteSessionIds = savedFavorites.map((id) => int.tryParse(id) ?? 0).toSet();
    });
  }

  Future<void> _toggleFavorite(int sessionId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      if (favoriteSessionIds.contains(sessionId)) {
        favoriteSessionIds.remove(sessionId);
      } else {
        favoriteSessionIds.add(sessionId);
      }
    });
    await prefs.setStringList(
      "favorite_sessions",
      favoriteSessionIds.map((id) => id.toString()).toList(),
    );
  }

  Future<void> _loadAgenda() async {
    setState(() => isLoading = true);
    
    // Try loading from cache first
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? cachedAgenda = prefs.getString("cached_agenda");

    if (cachedAgenda != null) {
      try {
        Map<String, dynamic> decodedData = json.decode(cachedAgenda);
        Map<String, List<Map<String, dynamic>>> parsedAgenda = {};

        decodedData.forEach((key, value) {
          parsedAgenda[key] = List<Map<String, dynamic>>.from(value);
        });

        setState(() {
          agendaData = parsedAgenda;
          isLoading = false;
        });
        return;
      } catch (e) {
        print("❌ Error parsing cached agenda: $e");
      }
    }

    // Fetch from API
    try {
      String? token = await TokenManager.getToken();
      if (token == null) throw Exception('No authentication token found.');

      final response = await http.get(
        Uri.parse('https://btm.nigeriaenergysummit.com/api/v1/agendas'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> responseData = json.decode(response.body);
        List<dynamic> sessions = responseData['data'];

        Map<String, List<Map<String, dynamic>>> groupedAgenda = {};
        Map<String, String> dateToDay = {
          "2025-02-24": "Day 1 • Mon",
          "2025-02-25": "Day 2 • Tue",
          "2025-02-26": "Day 3 • Wed",
          "2025-02-27": "Day 4 • Thu",
        };

        for (var session in sessions) {
          String? sessionDate = session['date'];
          if (sessionDate == null) continue;

          String dayLabel = dateToDay[sessionDate] ?? sessionDate;

          if (!groupedAgenda.containsKey(dayLabel)) {
            groupedAgenda[dayLabel] = [];
          }

          groupedAgenda[dayLabel]?.add({
            "id": session['id'],
            "title": session['name'],
            "date": sessionDate,
            "time": session['time'],
            "speaker": session['speaker']?['name'] ?? "TBA",
            "photo": session['speaker']?['photo'] ?? "",
            "venue": session['venue'] ?? "Main Hall",
            "type": session['type'] ?? "Session",
          });
        }

        setState(() {
          agendaData = groupedAgenda;
          isLoading = false;
        });

        // Cache the data
        Map<String, dynamic> serializableAgenda = {};
        agendaData.forEach((key, value) => serializableAgenda[key] = value);
        await prefs.setString("cached_agenda", json.encode(serializableAgenda));
      }
    } catch (e) {
      print('❌ Error fetching agenda: $e');
      setState(() => isLoading = false);
    }
  }

  List<Map<String, dynamic>> _getFilteredSessions(List<Map<String, dynamic>> sessions) {
    return sessions.where((session) {
      bool matchesSearch = searchQuery.isEmpty ||
          session['title'].toString().toLowerCase().contains(searchQuery.toLowerCase()) ||
          session['speaker'].toString().toLowerCase().contains(searchQuery.toLowerCase());
      
      bool matchesTrack = selectedTrack == null || 
          selectedTrack == 'All' ||
          session['type'] == selectedTrack;
      
      return matchesSearch && matchesTrack;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.offWhite, AppTheme.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildSearchBar(),
              _buildTrackFilters(),
              _buildTabBar(),
              Expanded(child: _buildTabContent()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space20),
      decoration: BoxDecoration(
        color: AppTheme.white,
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: AppTheme.primaryGreen),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: AppTheme.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Event Agenda', style: AppTheme.h4),
                Text(
                  '24-27 February 2025',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.primaryGreen),
            onPressed: _loadAgenda,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.space20),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          boxShadow: AppTheme.shadowSmall,
        ),
        child: TextField(
          onChanged: (value) => setState(() => searchQuery = value),
          decoration: InputDecoration(
            hintText: 'Search sessions or speakers...',
            prefixIcon: const Icon(Icons.search, color: AppTheme.mediumGray),
            suffixIcon: searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: AppTheme.mediumGray),
                    onPressed: () => setState(() => searchQuery = ''),
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppTheme.space16,
              vertical: AppTheme.space16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTrackFilters() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.space20),
        itemCount: tracks.length,
        itemBuilder: (context, index) {
          final track = tracks[index];
          final isSelected = selectedTrack == track || (selectedTrack == null && track == 'All');
          
          return Padding(
            padding: const EdgeInsets.only(right: AppTheme.space8),
            child: GestureDetector(
              onTap: () => setState(() => selectedTrack = track == 'All' ? null : track),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.space20,
                  vertical: AppTheme.space12,
                ),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppTheme.accentGradient : null,
                  color: isSelected ? null : AppTheme.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : AppTheme.lightGray,
                  ),
                  boxShadow: isSelected ? AppTheme.shadowSmall : null,
                ),
                child: Text(
                  track,
                  style: AppTheme.bodyMedium.copyWith(
                    color: isSelected ? AppTheme.white : AppTheme.secondaryBlue,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabBar() {
    if (agendaData.isEmpty) return const SizedBox.shrink();
    
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppTheme.space16),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        labelColor: AppTheme.primaryBlue,
        unselectedLabelColor: AppTheme.mediumGray,
        labelStyle: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
        indicator: BoxDecoration(
          color: AppTheme.secondaryGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        ),
        indicatorPadding: const EdgeInsets.symmetric(horizontal: AppTheme.space8),
        tabs: agendaData.keys.map((day) => Tab(text: day)).toList(),
      ),
    );
  }

  Widget _buildTabContent() {
    if (isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: AppTheme.primaryGreen),
            const SizedBox(height: AppTheme.space16),
            Text('Loading agenda...', style: AppTheme.bodyMedium),
          ],
        ),
      );
    }

    if (agendaData.isEmpty) {
      return const EmptyState(
        icon: Icons.event_busy,
        title: 'No Agenda Available',
        message: 'The event schedule will be published soon.',
      );
    }

    return TabBarView(
      controller: _tabController,
      children: agendaData.entries.map((entry) {
        final sessions = _getFilteredSessions(entry.value);
        
        if (sessions.isEmpty) {
          return const EmptyState(
            icon: Icons.search_off,
            title: 'No Sessions Found',
            message: 'Try adjusting your search or filters.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppTheme.space20),
          itemCount: sessions.length,
          itemBuilder: (context, index) => _buildSessionCard(sessions[index]),
        );
      }).toList(),
    );
  }

  Widget _buildSessionCard(Map<String, dynamic> session) {
    final isFavorite = favoriteSessionIds.contains(session['id']);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.space16),
      child: PremiumCard(
        onTap: () => _showSessionDetails(session),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Time and Favorite
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.space12,
                    vertical: AppTheme.space8,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.access_time, color: AppTheme.white, size: 16),
                      const SizedBox(width: AppTheme.space4),
                      Text(
                        session['time'] ?? 'TBA',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    isFavorite ? Icons.bookmark : Icons.bookmark_border,
                    color: isFavorite ? AppTheme.accentGold : AppTheme.mediumGray,
                  ),
                  onPressed: () => _toggleFavorite(session['id']),
                ),
              ],
            ),
            
            const SizedBox(height: AppTheme.space12),
            
            // Session Title
            Text(
              session['title'] ?? 'Untitled Session',
              style: AppTheme.h5,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            
            const SizedBox(height: AppTheme.space12),
            
            // Speaker Info
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppTheme.primaryGreen.withOpacity(0.2),
                  child: session['photo'] != null && session['photo'].isNotEmpty
                      ? ClipOval(
                          child: Image.network(
                            session['photo'],
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.person,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                        )
                      : const Icon(Icons.person, color: AppTheme.primaryGreen),
                ),
                const SizedBox(width: AppTheme.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session['speaker'] ?? 'TBA',
                        style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: AppTheme.space4),
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 14, color: AppTheme.mediumGray),
                          const SizedBox(width: AppTheme.space4),
                          Text(
                            session['venue'] ?? 'Main Hall',
                            style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showSessionDetails(Map<String, dynamic> session) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(AppTheme.radiusXLarge),
            topRight: Radius.circular(AppTheme.radiusXLarge),
          ),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: AppTheme.space12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.lightGray,
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.space24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Time and Type
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.space12,
                            vertical: AppTheme.space8,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                          ),
                          child: Text(
                            session['time'] ?? 'TBA',
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppTheme.space8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.space12,
                            vertical: AppTheme.space8,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                          ),
                          child: Text(
                            session['type'] ?? 'Session',
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.primaryGreen,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: AppTheme.space16),
                    
                    // Title
                    Text(session['title'] ?? 'Untitled Session', style: AppTheme.h3),
                    
                    const SizedBox(height: AppTheme.space24),
                    
                    // Speaker
                    Text('Speaker', style: AppTheme.h5),
                    const SizedBox(height: AppTheme.space12),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: AppTheme.secondaryGreen.withOpacity(0.2),
                          child: const Icon(Icons.person, color: AppTheme.secondaryGreen, size: 32),
                        ),
                        const SizedBox(width: AppTheme.space16),
                        Expanded(
                          child: Text(
                            session['speaker'] ?? 'TBA',
                            style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: AppTheme.space24),
                    
                    // Venue
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: AppTheme.primaryGreen),
                        const SizedBox(width: AppTheme.space8),
                        Text(
                          session['venue'] ?? 'Main Hall',
                          style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: AppTheme.space32),
                    
                    // Actions
                    Row(
                      children: [
                        Expanded(
                          child: PremiumButton(
                            text: 'Set Reminder',
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Reminder set!')),
                              );
                            },
                            icon: Icons.notifications,
                          ),
                        ),
                        const SizedBox(width: AppTheme.space12),
                        PremiumButton(
                          text: '',
                          onPressed: () => _toggleFavorite(session['id']),
                          icon: favoriteSessionIds.contains(session['id'])
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                          width: 60,
                          color: AppTheme.accentGold,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
