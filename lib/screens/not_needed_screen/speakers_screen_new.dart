import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../theme/app_theme.dart';
import '../widgets/premium_components.dart';
import '../utils/token_manager.dart';
import 'package:cached_network_image/cached_network_image.dart';

class SpeakersScreenNew extends StatefulWidget {
  const SpeakersScreenNew({Key? key}) : super(key: key);

  @override
  State<SpeakersScreenNew> createState() => _SpeakersScreenNewState();
}

class _SpeakersScreenNewState extends State<SpeakersScreenNew> {
  List<Map<String, dynamic>> speakers = [];
  List<Map<String, dynamic>> filteredSpeakers = [];
  bool isLoading = true;
  bool isGridView = true;
  String searchQuery = '';
  String? selectedTrack;

  final List<String> tracks = ['All', 'Keynote', 'Technical', 'Panel', 'Workshop'];

  @override
  void initState() {
    super.initState();
    _loadSpeakers();
  }

  Future<void> _loadSpeakers() async {
    setState(() => isLoading = true);

    try {
      String? token = await TokenManager.getToken();
      if (token == null) throw Exception('No authentication token found.');

      final response = await http.get(
        Uri.parse('https://btm.nigeriaenergysummit.com/api/v1/speakers'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          speakers = List<Map<String, dynamic>>.from(data['data'] ?? []);
          filteredSpeakers = speakers;
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load speakers');
      }
    } catch (e) {
      print('❌ Error loading speakers: $e');
      setState(() => isLoading = false);
    }
  }

  void _filterSpeakers() {
    setState(() {
      filteredSpeakers = speakers.where((speaker) {
        bool matchesSearch = searchQuery.isEmpty ||
            speaker['name'].toString().toLowerCase().contains(searchQuery.toLowerCase()) ||
            (speaker['title'] ?? '').toString().toLowerCase().contains(searchQuery.toLowerCase());

        bool matchesTrack = selectedTrack == null ||
            selectedTrack == 'All' ||
            (speaker['category'] ?? 'General') == selectedTrack;

        return matchesSearch && matchesTrack;
      }).toList();
    });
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
              Expanded(child: _buildSpeakersList()),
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
                Text('Speakers', style: AppTheme.h4),
                Text(
                  '${filteredSpeakers.length} Industry Leaders',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              isGridView ? Icons.view_list : Icons.grid_view,
              color: AppTheme.primaryGreen,
            ),
            onPressed: () => setState(() => isGridView = !isGridView),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.primaryGreen),
            onPressed: _loadSpeakers,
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
          onChanged: (value) {
            searchQuery = value;
            _filterSpeakers();
          },
          decoration: InputDecoration(
            hintText: 'Search speakers...',
            prefixIcon: const Icon(Icons.search, color: AppTheme.mediumGray),
            suffixIcon: searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: AppTheme.mediumGray),
                    onPressed: () {
                      searchQuery = '';
                      _filterSpeakers();
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.all(AppTheme.space16),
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
              onTap: () {
                selectedTrack = track == 'All' ? null : track;
                _filterSpeakers();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.space20,
                  vertical: AppTheme.space12,
                ),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppTheme.primaryGradient : null,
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

  Widget _buildSpeakersList() {
    if (isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: AppTheme.primaryGreen),
            const SizedBox(height: AppTheme.space16),
            Text('Loading speakers...', style: AppTheme.bodyMedium),
          ],
        ),
      );
    }

    if (filteredSpeakers.isEmpty) {
      return const EmptyState(
        icon: Icons.people_outline,
        title: 'No Speakers Found',
        message: 'Try adjusting your search or filters.',
      );
    }

    return isGridView ? _buildGridView() : _buildListView();
  }

  Widget _buildGridView() {
    return GridView.builder(
      padding: const EdgeInsets.all(AppTheme.space20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppTheme.space16,
        mainAxisSpacing: AppTheme.space16,
        childAspectRatio: 0.75,
      ),
      itemCount: filteredSpeakers.length,
      itemBuilder: (context, index) => _buildSpeakerGridCard(filteredSpeakers[index]),
    );
  }

  Widget _buildListView() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.space20),
      itemCount: filteredSpeakers.length,
      itemBuilder: (context, index) => _buildSpeakerListCard(filteredSpeakers[index]),
    );
  }

  Widget _buildSpeakerGridCard(Map<String, dynamic> speaker) {
    return GestureDetector(
      onTap: () => _showSpeakerDetails(speaker),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          boxShadow: AppTheme.shadowSmall,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Speaker Photo
            Container(
              height: 160,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppTheme.radiusMedium),
                  topRight: Radius.circular(AppTheme.radiusMedium),
                ),
              ),
              child: Stack(
                children: [
                  if (speaker['photo'] != null)
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(AppTheme.radiusMedium),
                        topRight: Radius.circular(AppTheme.radiusMedium),
                      ),
                      child: CachedNetworkImage(
                        imageUrl: speaker['photo'],
                        width: double.infinity,
                        height: 160,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const Center(
                          child: CircularProgressIndicator(color: AppTheme.white),
                        ),
                        errorWidget: (context, url, error) => const Center(
                          child: Icon(Icons.person, size: 60, color: AppTheme.white),
                        ),
                      ),
                    )
                  else
                    const Center(
                      child: Icon(Icons.person, size: 60, color: AppTheme.white),
                    ),
                ],
              ),
            ),

            // Speaker Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.space12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      speaker['name'] ?? 'Unknown',
                      style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w700),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      speaker['title'] ?? 'Speaker',
                      style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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

  Widget _buildSpeakerListCard(Map<String, dynamic> speaker) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.space16),
      child: PremiumCard(
        onTap: () => _showSpeakerDetails(speaker),
        child: Row(
          children: [
            // Speaker Photo
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                child: speaker['photo'] != null
                    ? CachedNetworkImage(
                        imageUrl: speaker['photo'],
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const Center(
                          child: CircularProgressIndicator(color: AppTheme.white),
                        ),
                        errorWidget: (context, url, error) => const Icon(
                          Icons.person,
                          size: 40,
                          color: AppTheme.white,
                        ),
                      )
                    : const Icon(Icons.person, size: 40, color: AppTheme.white),
              ),
            ),

            const SizedBox(width: AppTheme.space16),

            // Speaker Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    speaker['name'] ?? 'Unknown',
                    style: AppTheme.h5,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppTheme.space4),
                  Text(
                    speaker['title'] ?? 'Speaker',
                    style: AppTheme.bodySmall.copyWith(color: AppTheme.mediumGray),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            const Icon(Icons.arrow_forward_ios, size: 16, color: AppTheme.mediumGray),
          ],
        ),
      ),
    );
  }

  void _showSpeakerDetails(Map<String, dynamic> speaker) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Speaker Photo Header
                    Container(
                      height: 250,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                      ),
                      child: speaker['photo'] != null
                          ? CachedNetworkImage(
                              imageUrl: speaker['photo'],
                              fit: BoxFit.cover,
                              placeholder: (context, url) => const Center(
                                child: CircularProgressIndicator(color: AppTheme.white),
                              ),
                              errorWidget: (context, url, error) => const Center(
                                child: Icon(Icons.person, size: 100, color: AppTheme.white),
                              ),
                            )
                          : const Center(
                              child: Icon(Icons.person, size: 100, color: AppTheme.white),
                            ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(AppTheme.space24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Name
                          Text(speaker['name'] ?? 'Unknown', style: AppTheme.h2),
                          const SizedBox(height: AppTheme.space8),

                          // Title
                          Text(
                            speaker['title'] ?? 'Speaker',
                            style: AppTheme.bodyLarge.copyWith(
                              color: AppTheme.primaryGreen,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: AppTheme.space24),

                          // Bio
                          if (speaker['bio'] != null) ...[
                            Text('Biography', style: AppTheme.h4),
                            const SizedBox(height: AppTheme.space12),
                            Text(
                              speaker['bio'],
                              style: AppTheme.bodyMedium,
                            ),
                            const SizedBox(height: AppTheme.space24),
                          ],

                          // Organization
                          if (speaker['organization'] != null) ...[
                            Row(
                              children: [
                                const Icon(Icons.business, color: AppTheme.primaryGreen),
                                const SizedBox(width: AppTheme.space12),
                                Expanded(
                                  child: Text(
                                    speaker['organization'],
                                    style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppTheme.space16),
                          ],

                          // Social Links (if available)
                          Text('Connect', style: AppTheme.h5),
                          const SizedBox(height: AppTheme.space12),
                          Row(
                            children: [
                              _buildSocialButton(Icons.language, 'Website'),
                              const SizedBox(width: AppTheme.space8),
                              _buildSocialButton(Icons.mail, 'Email'),
                              const SizedBox(width: AppTheme.space8),
                              _buildSocialButton(Icons.link, 'LinkedIn'),
                            ],
                          ),

                          const SizedBox(height: AppTheme.space32),

                          PremiumButton(
                            text: 'View Sessions',
                            onPressed: () {
                              Navigator.pop(context);
                              // Navigate to agenda with this speaker's sessions
                            },
                            icon: Icons.calendar_today,
                          ),
                        ],
                      ),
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

  Widget _buildSocialButton(IconData icon, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppTheme.space12),
        decoration: BoxDecoration(
          color: AppTheme.primaryGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppTheme.primaryGreen, size: 24),
            const SizedBox(height: AppTheme.space4),
            Text(
              label,
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.primaryGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
