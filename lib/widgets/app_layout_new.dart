import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../screens/home_screen_new.dart';
import '../screens/message_screen.dart';
import '../screens/contacts_screen.dart';
import '../screens/profile_screen_new.dart';
import '../screens/login_screen_new.dart';
import '../screens/notifications_screen.dart';
import '../screens/agenda_screen_new.dart';
import '../screens/live_feed_screen.dart';
import '../screens/speakers_screen_new.dart';
import '../screens/help_chat_screen.dart';

class AppLayoutNew extends StatefulWidget {
  final Widget child;
  final int currentIndex;

  const AppLayoutNew({
    Key? key,
    required this.child,
    this.currentIndex = 0,
  }) : super(key: key);

  @override
  State<AppLayoutNew> createState() => _AppLayoutNewState();
}

class _AppLayoutNewState extends State<AppLayoutNew> with SingleTickerProviderStateMixin {
  String _firstName = "Guest";
  String _lastName = "";
  bool _isLoading = true;
  bool hasUnreadNotifications = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late AnimationController _drawerAnimationController;

  final List<Widget> _screens = [
    const HomeScreenNew(),
    MessageScreen(),
    ContactsScreen(),
    const ProfileScreenNew(),
  ];

  @override
  void initState() {
    super.initState();
    _loadUserDetails();
    _checkUnreadNotifications();
    _drawerAnimationController = AnimationController(
      duration: AppAnimations.normal,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _drawerAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadUserDetails() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _firstName = prefs.getString('user_firstname') ?? "Digital";
      _lastName = prefs.getString('user_lastname') ?? "Nigeria";
      _isLoading = false;
    });
  }

  Future<void> _checkUnreadNotifications() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      hasUnreadNotifications = prefs.getBool("has_unread_notifications") ?? false;
    });
  }

  void _onItemTapped(int index) {
    if (widget.currentIndex == index) {
      if (index == 0) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                AppLayoutNew(child: _screens[0], currentIndex: 0),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
      return;
    }

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            AppLayoutNew(child: _screens[index], currentIndex: index),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  void _navigateToScreen(Widget screen) {
    Navigator.pop(context); // Close drawer
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => screen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;
          var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
      ),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          ),
          title: Row(
            children: [
              Icon(Icons.logout, color: AppTheme.error),
              const SizedBox(width: AppTheme.space12),
              Text("Logout", style: AppTheme.h5),
            ],
          ),
          content: Text(
            "Are you sure you want to log out?",
            style: AppTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: TextStyle(color: AppTheme.mediumGray)),
            ),
            ElevatedButton(
              onPressed: () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreenNew()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.error,
              ),
              child: const Text("Logout"),
            ),
          ],
        );
      },
    );
  }

  void _openNotificationsScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => NotificationsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (widget.currentIndex != 0) {
          _onItemTapped(0);
          return false;
        }
        return true;
      },
      child: Scaffold(
        key: _scaffoldKey,
        extendBodyBehindAppBar: true,
        appBar: _buildModernAppBar(),
        body: widget.child,
        drawer: _buildModernDrawer(),
        bottomNavigationBar: _buildModernBottomNav(),
      ),
    );
  }

  PreferredSizeWidget _buildModernAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(70),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.white.withOpacity(0.8),
              border: Border(
                bottom: BorderSide(
                  color: AppTheme.lightGray.withOpacity(0.5),
                  width: 1,
                ),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.space16,
                  vertical: AppTheme.space8,
                ),
                child: Row(
                  children: [
                    // Menu Button
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.menu, color: AppTheme.primaryGreen),
                        onPressed: () {
                          _scaffoldKey.currentState?.openDrawer();
                          _drawerAnimationController.forward();
                        },
                      ),
                    ),

                    const SizedBox(width: AppTheme.space12),

                    // User Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Hello, $_firstName",
                            style: AppTheme.h5.copyWith(
                              color: AppTheme.secondaryBlue,
                            ),
                          ),
                          Text(
                            "Welcome back!",
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.mediumGray,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Notification Button
                    Container(
                      margin: const EdgeInsets.only(right: AppTheme.space8),
                      decoration: BoxDecoration(
                        color: hasUnreadNotifications
                            ? AppTheme.error.withOpacity(0.1)
                            : AppTheme.lightGray.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                      ),
                      child: IconButton(
                        icon: Stack(
                          children: [
                            Icon(
                              Icons.notifications,
                              color: hasUnreadNotifications
                                  ? AppTheme.error
                                  : AppTheme.mediumGray,
                            ),
                            if (hasUnreadNotifications)
                              Positioned(
                                right: 0,
                                top: 0,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.error,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        onPressed: _openNotificationsScreen,
                      ),
                    ),

                    // Profile Avatar
                    GestureDetector(
                      onTap: () => _onItemTapped(3),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                          boxShadow: AppTheme.shadowSmall,
                        ),
                        child: const Icon(Icons.person, color: AppTheme.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernDrawer() {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.white, AppTheme.offWhite],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Drawer Header
              Container(
                padding: const EdgeInsets.all(AppTheme.space24),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(AppTheme.radiusXLarge),
                    bottomRight: Radius.circular(AppTheme.radiusXLarge),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppTheme.white,
                        borderRadius: BorderRadius.circular(AppTheme.radiusXLarge),
                        boxShadow: AppTheme.shadowMedium,
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 40,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                    const SizedBox(height: AppTheme.space16),
                    Text(
                      "$_firstName $_lastName",
                      style: AppTheme.h4.copyWith(color: AppTheme.white),
                    ),
                    const SizedBox(height: AppTheme.space4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.space12,
                        vertical: AppTheme.space4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                      ),
                      child: Text(
                        "Attendee",
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppTheme.space16),

              // Menu Items
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: AppTheme.space16),
                  children: [
                    _buildDrawerItem(Icons.home, "Home", () => _onItemTapped(0)),
                    _buildDrawerItem(Icons.message, "Messages", () => _onItemTapped(1)),
                    _buildDrawerItem(Icons.contacts, "Contacts", () => _onItemTapped(2)),
                    _buildDrawerItem(Icons.person, "Profile", () => _onItemTapped(3)),
                    const Divider(height: AppTheme.space32),
                    _buildDrawerItem(
                      Icons.calendar_today,
                      "Agenda",
                      () => _navigateToScreen(const AgendaScreenNew()),
                    ),
                    _buildDrawerItem(
                      Icons.live_tv,
                      "Live Feed",
                      () => _navigateToScreen(LiveFeedScreen()),
                    ),
                    _buildDrawerItem(
                      Icons.mic,
                      "Speakers",
                      () => _navigateToScreen(const SpeakersScreenNew()),
                    ),
                    _buildDrawerItem(
                      Icons.help,
                      "Help Desk",
                      () => _navigateToScreen(HelpChatScreen()),
                    ),
                  ],
                ),
              ),

              // Logout Button
              Padding(
                padding: const EdgeInsets.all(AppTheme.space16),
                child: Material(
                  color: AppTheme.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  child: InkWell(
                    onTap: _logout,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.space16),
                      child: Row(
                        children: [
                          const Icon(Icons.logout, color: AppTheme.error),
                          const SizedBox(width: AppTheme.space12),
                          Text(
                            "Logout",
                            style: AppTheme.bodyMedium.copyWith(
                              color: AppTheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.space8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          child: Container(
            padding: const EdgeInsets.all(AppTheme.space16),
            child: Row(
              children: [
                Icon(icon, color: AppTheme.primaryGreen, size: 24),
                const SizedBox(width: AppTheme.space16),
                Text(
                  title,
                  style: AppTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.space16,
            vertical: AppTheme.space8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home, "Home", 0),
              _buildNavItem(Icons.message, "Messages", 1),
              _buildNavItem(Icons.contacts, "Contacts", 2),
              _buildNavItem(Icons.person, "Profile", 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = widget.currentIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => _onItemTapped(index),
        child: AnimatedContainer(
          duration: AppAnimations.fast,
          padding: const EdgeInsets.symmetric(vertical: AppTheme.space8),
          decoration: BoxDecoration(
            gradient: isSelected ? AppTheme.primaryGradient : null,
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? AppTheme.white : AppTheme.mediumGray,
                size: 24,
              ),
              const SizedBox(height: AppTheme.space4),
              Text(
                label,
                style: AppTheme.bodySmall.copyWith(
                  color: isSelected ? AppTheme.white : AppTheme.mediumGray,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
