import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'dart:math' as math;
import '../widgets/app_layout.dart';

class NetworkingScreen extends StatefulWidget {
  @override
  _NetworkingScreenState createState() => _NetworkingScreenState();
}

class _NetworkingScreenState extends State<NetworkingScreen> with TickerProviderStateMixin {
  // Connection states for each attendee
  Map<String, String> connectionStates = {}; // 'none', 'pending', 'connected'
  
  // Tailwind-inspired color palette
  static const Color primary = Color(0xFF006837);
  static const Color primaryLight = Color(0xFF10B981);
  static const Color accent = Color(0xFFD4AF37);
  static const Color dark = Color(0xFF111827);
  static const Color darkLight = Color(0xFF1F2937);
  static const Color lightGray = Color(0xFFF3F4F6);
  static const Color mediumGray = Color(0xFF9CA3AF);
  
  String searchQuery = "";
  String selectedFilter = "All";
  List<String> industryFilters = ["All", "AI & ML", "Web3", "Fintech", "Energy", "E-Gov", "IoT", "Cybersecurity"];
  
  late AnimationController _headerAnimController;
  late AnimationController _pulseController;
  late Animation<double> _headerAnimation;
  late Animation<double> _pulseAnimation;
  
  int carouselIndex = 0;
  
  // Mock attendees with privacy opt-in and interests
  List<Map<String, dynamic>> attendees = [
    {
      "name": "Alice Johnson",
      "role": "AI Research Lead",
      "company": "TechCorp",
      "image": "assets/images/user1.png",
      "interests": ["AI & ML", "Web3"],
      "optedIn": true,
      "connections": 247,
      "bio": "Leading AI innovation in emerging markets"
    },
    {
      "name": "Bob Williams",
      "role": "Blockchain Developer",
      "company": "CryptoStart",
      "image": "assets/images/user2.png",
      "interests": ["Web3", "Fintech"],
      "optedIn": true,
      "connections": 189,
      "bio": "Building decentralized solutions for Africa"
    },
    {
      "name": "Catherine Lee",
      "role": "Energy Analyst",
      "company": "PowerGrid Inc",
      "image": "assets/images/user3.png",
      "interests": ["Energy", "IoT"],
      "optedIn": true,
      "connections": 156,
      "bio": "Sustainable energy solutions expert"
    },
    {
      "name": "David Brown",
      "role": "Cybersecurity Expert",
      "company": "SecureNet",
      "image": "assets/images/user4.png",
      "interests": ["Cybersecurity", "AI & ML"],
      "optedIn": false, // Not opted in - won't show
      "connections": 312,
      "bio": "Protecting digital infrastructure"
    },
    {
      "name": "Emma Watson",
      "role": "Fintech Strategist",
      "company": "FinanceHub",
      "image": "assets/images/user5.png",
      "interests": ["Fintech", "Web3"],
      "optedIn": true,
      "connections": 278,
      "bio": "Digital banking transformation specialist"
    },
    {
      "name": "Frank Nelson",
      "role": "IoT Engineer",
      "company": "SmartTech",
      "image": "assets/images/user6.png",
      "interests": ["IoT", "AI & ML"],
      "optedIn": true,
      "connections": 143,
      "bio": "Connecting the world through smart devices"
    },
    {
      "name": "Grace Hopper",
      "role": "E-Gov Consultant",
      "company": "GovTech Solutions",
      "image": "assets/images/user7.png",
      "interests": ["E-Gov", "Cybersecurity"],
      "optedIn": true,
      "connections": 298,
      "bio": "Digitizing government services"
    },
    {
      "name": "Hank Green",
      "role": "ML Engineer",
      "company": "DataCorp",
      "image": "assets/images/user8.png",
      "interests": ["AI & ML", "IoT"],
      "optedIn": true,
      "connections": 201,
      "bio": "Machine learning for social impact"
    },
    {
      "name": "Ivy Taylor",
      "role": "Web3 Architect",
      "company": "BlockChain Nigeria",
      "image": "assets/images/user9.png",
      "interests": ["Web3", "Fintech"],
      "optedIn": false, // Not opted in
      "connections": 334,
      "bio": "Architecting the decentralized future"
    },
    {
      "name": "Jack Black",
      "role": "Energy Tech CEO",
      "company": "SolarWave",
      "image": "assets/images/user10.png",
      "interests": ["Energy", "AI & ML"],
      "optedIn": true,
      "connections": 412,
      "bio": "Solar energy innovation pioneer"
    },
  ];

  @override
  void initState() {
    super.initState();
    
    // Initialize animations
    _headerAnimController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _pulseController = AnimationController(
      duration: Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    
    _headerAnimation = CurvedAnimation(
      parent: _headerAnimController,
      curve: Curves.elasticOut,
    );
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    _headerAnimController.forward();
    
    // Initialize connection states
    for (var attendee in attendees) {
      connectionStates[attendee['name']] = 'none';
    }
  }

  @override
  void dispose() {
    _headerAnimController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  // Filter attendees by opt-in, search, and interest
  List<Map<String, dynamic>> get filteredAttendees {
    return attendees.where((attendee) {
      // Only show opted-in attendees
      if (attendee['optedIn'] != true) return false;
      
      // Search filter
      bool matchesSearch = searchQuery.isEmpty ||
          attendee['name'].toString().toLowerCase().contains(searchQuery.toLowerCase()) ||
          attendee['role'].toString().toLowerCase().contains(searchQuery.toLowerCase()) ||
          attendee['company'].toString().toLowerCase().contains(searchQuery.toLowerCase());
      
      // Industry/Interest filter
      bool matchesFilter = selectedFilter == "All" ||
          (attendee['interests'] as List).contains(selectedFilter);
      
      return matchesSearch && matchesFilter;
    }).toList();
  }
  
  // Get featured attendees for carousel
  List<Map<String, dynamic>> get featuredAttendees {
    return attendees.where((a) => a['optedIn'] == true).take(5).toList();
  }
  
  // Handle connection button tap with animation
  void _handleConnection(String name) {
    setState(() {
      if (connectionStates[name] == 'none') {
        connectionStates[name] = 'pending';
        
        // Simulate API call - auto-accept after 2 seconds
        Future.delayed(Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              connectionStates[name] = 'connected';
            });
            
            // Show success message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.white),
                    SizedBox(width: 12),
                    Text('Connected with $name!', style: GoogleFonts.poppins()),
                  ],
                ),
                backgroundColor: primaryLight,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                duration: Duration(seconds: 2),
              ),
            );
          }
        });
      } else if (connectionStates[name] == 'connected') {
        // Disconnect
        connectionStates[name] = 'none';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Disconnected from $name', style: GoogleFonts.poppins()),
            backgroundColor: mediumGray,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [lightGray, Colors.white],
          ),
        ),
        child: Column(
          children: [
            // Animated Header
            ScaleTransition(
              scale: _headerAnimation,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primary, primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primary.withOpacity(0.4),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title with pulse animation
                        Row(
                          children: [
                            ScaleTransition(
                              scale: _pulseAnimation,
                              child: Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(Icons.people, color: Colors.white, size: 32),
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Network & Connect',
                                    style: GoogleFonts.poppins(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    '${filteredAttendees.length} attendees available',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: Colors.white.withOpacity(0.9),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20),
                        
                        // Search Bar with animation
                        TweenAnimationBuilder(
                          duration: Duration(milliseconds: 800),
                          tween: Tween<double>(begin: 0, end: 1),
                          builder: (context, double value, child) {
                            return Transform.translate(
                              offset: Offset(0, 20 * (1 - value)),
                              child: Opacity(
                                opacity: value,
                                child: child,
                              ),
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 12,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: TextField(
                              onChanged: (value) => setState(() => searchQuery = value),
                              style: GoogleFonts.poppins(fontSize: 15),
                              decoration: InputDecoration(
                                hintText: 'Search by name, role, company...',
                                hintStyle: GoogleFonts.poppins(color: mediumGray, fontSize: 15),
                                prefixIcon: Icon(Icons.search, color: primary, size: 24),
                                suffixIcon: searchQuery.isNotEmpty
                                    ? IconButton(
                                        icon: Icon(Icons.clear, color: mediumGray),
                                        onPressed: () => setState(() => searchQuery = ''),
                                      )
                                    : null,
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 16),
                        
                        // Filter Chips with stagger animation
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: industryFilters.asMap().entries.map((entry) {
                              int index = entry.key;
                              String filter = entry.value;
                              bool isSelected = selectedFilter == filter;
                              
                              return TweenAnimationBuilder(
                                duration: Duration(milliseconds: 400 + (index * 100)),
                                tween: Tween<double>(begin: 0, end: 1),
                                builder: (context, double value, child) {
                                  return Transform.scale(
                                    scale: value,
                                    child: Opacity(
                                      opacity: value,
                                      child: child,
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    selected: isSelected,
                                    label: Text(
                                      filter,
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected ? Colors.white : dark,
                                      ),
                                    ),
                                    backgroundColor: Colors.white,
                                    selectedColor: accent,
                                    checkmarkColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                      side: BorderSide(
                                        color: isSelected ? accent : mediumGray.withOpacity(0.3),
                                        width: 2,
                                      ),
                                    ),
                                    onSelected: (selected) {
                                      setState(() => selectedFilter = filter);
                                    },
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Featured Attendees Carousel
                    if (featuredAttendees.isNotEmpty) ...[
                      Padding(
                        padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
                        child: Row(
                          children: [
                            Icon(Icons.star, color: accent, size: 24),
                            SizedBox(width: 8),
                            Text(
                              'Featured Professionals',
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: dark,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildFeaturedCarousel(),
                      SizedBox(height: 24),
                    ],
                    
                    // All Attendees Section
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'All Attendees',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: dark,
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: primaryLight.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: primaryLight.withOpacity(0.3)),
                            ),
                            child: Text(
                              '${filteredAttendees.length} found',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: primaryLight,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 12),
                    
                    // Attendees Grid
                    if (filteredAttendees.isEmpty)
                      _buildEmptyState()
                    else
                      _buildAttendeesGrid(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Build animated featured carousel
  Widget _buildFeaturedCarousel() {
    return CarouselSlider.builder(
      itemCount: featuredAttendees.length,
      options: CarouselOptions(
        height: 220,
        autoPlay: true,
        autoPlayInterval: Duration(seconds: 4),
        autoPlayAnimationDuration: Duration(milliseconds: 1200),
        autoPlayCurve: Curves.easeInOutCubic,
        enlargeCenterPage: true,
        enlargeFactor: 0.25,
        viewportFraction: 0.85,
        onPageChanged: (index, reason) {
          setState(() => carouselIndex = index);
        },
      ),
      itemBuilder: (context, index, realIndex) {
        var attendee = featuredAttendees[index];
        return _buildFeaturedCard(attendee, index);
      },
    );
  }

  // Build featured card with parallax effect
  Widget _buildFeaturedCard(Map<String, dynamic> attendee, int index) {
    String name = attendee['name'];
    String state = connectionStates[name] ?? 'none';
    
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      margin: EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primary, primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.4),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            top: -30,
            right: -30,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -20,
            left: -20,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
          ),
          
          // Content
          Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Avatar with glow effect
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: accent.withOpacity(0.6),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 35,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 32,
                          backgroundColor: lightGray,
                          child: Icon(Icons.person, color: primary, size: 40),
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            attendee['name'],
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            attendee['role'],
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: Colors.white.withOpacity(0.9),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            attendee['company'],
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.7),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                
                // Interest tags
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: (attendee['interests'] as List).take(2).map((interest) {
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: accent.withOpacity(0.6)),
                      ),
                      child: Text(
                        interest,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                
                Spacer(),
                
                // Connection button
                _buildConnectionButton(name, state, isCarousel: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
    return Scaffold(
      appBar: AppBar(title: Text("Networking")),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: EdgeInsets.all(10),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                  currentPage = 0; // Reset pagination on new search
                });
              },
              decoration: InputDecoration(
                labelText: "Search attendees...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: paginatedAttendees.length,
              itemBuilder: (context, index) {
                var attendee = paginatedAttendees[index];
                return Card(
                  margin: EdgeInsets.all(10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage: AssetImage(attendee["image"]!),
                    ),
                    title: Text(attendee["name"]!, style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(attendee["role"]!),
                    trailing: ElevatedButton(
                      onPressed: () {
                        _sendConnectionRequest(attendee["name"]!);
                      },
                      child: Text("Connect"),
                    ),
                  ),
                );
              },
            ),
          ),

          // Pagination Controls
          if (filteredAttendees.length > itemsPerPage)
            Padding(
              padding: EdgeInsets.all(10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    onPressed: currentPage > 0 ? _previousPage : null,
                    child: Text("Previous"),
                  ),
                  Text("Page ${currentPage + 1}"),
                  ElevatedButton(
                    onPressed: (currentPage + 1) * itemsPerPage < filteredAttendees.length
                        ? _nextPage
                        : null,
                    child: Text("Next"),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _sendConnectionRequest(String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Connection request sent to $name!")),
    );
  }
}
