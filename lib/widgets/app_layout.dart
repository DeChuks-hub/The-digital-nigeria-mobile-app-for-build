import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../screens/home_screen.dart';
import '../screens/agenda_screen.dart';
import '../screens/speakers_screen.dart';
import '../screens/networking_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/message_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/contacts_screen.dart';
import '../screens/login_screen_qr_only.dart'; // ✅ QR-ONLY login screen
import '../screens/live_feed_screen.dart';
import '../screens/help_chat_screen.dart';

class AppLayout extends StatefulWidget {
  final int initialIndex;

  AppLayout({this.initialIndex = 0});

  @override
  _AppLayoutState createState() => _AppLayoutState();
}

class _AppLayoutState extends State<AppLayout> {
  String _firstName = "Guest";
  String _lastName = "";
  bool _isLoading = true;
  bool hasUnreadNotifications = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late int _currentIndex;

  final List<Widget> _screens = [
    HomeScreen(),
    AgendaScreen(),
    SpeakersScreen(),
    NetworkingScreen(),
    NotificationsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _loadUserDetails();
    _checkUnreadNotifications();
  }

  Future<void> _loadUserDetails() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _firstName = prefs.getString('user_firstname') ?? "Guest";
      _lastName = prefs.getString('user_lastname') ?? "";
      _isLoading = false;
    });
  }

  Future<void> _checkUnreadNotifications() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      hasUnreadNotifications = prefs.getBool("has_unread_notifications") ?? false;
    });
  }

  /// ✅ **Handle Bottom Navigation**
  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  /// ✅ **Handle Side Menu Navigation**
  void _navigateToScreen(Widget screen, [int? index]) {
    Navigator.pop(context); // ✅ Close drawer

    if (index != null) {
      // ✅ If it's in the bottom bar, update footer navigation
      _onItemTapped(index);
    } else {
      // ✅ Otherwise, navigate normally
      Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
    }
  }

  /// ✅ **Logout Confirmation**
  void _logout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Logout"),
          content: Text("Are you sure you want to log out?"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
            TextButton(
              onPressed: () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreenQROnly()),
                      (route) => false,
                );
              },
              child: Text("Logout", style: TextStyle(color: Colors.red)),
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
        if (_currentIndex != 0) {
          _onItemTapped(0);
          return false;
        }
        return true;
      },
      child: Scaffold(
        key: _scaffoldKey,
        body: _screens[_currentIndex],
        drawer: _buildDrawer(),
      ),
    );
  }

  /// ✅ **Custom Header with Logo**
  PreferredSizeWidget _buildCustomAppBar() {
    return PreferredSize(
      preferredSize: Size.fromHeight(80),
      child: SafeArea(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Colors.green.withOpacity(0.9), Colors.white.withOpacity(0.2)],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.menu, color: Colors.white, size: 30),
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                  SizedBox(width: 10),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    icon: Stack(
                      children: [
                        Icon(Icons.notifications, color: Colors.green, size: 28),
                        if (hasUnreadNotifications)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(width: 10, height: 10, decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                          ),
                      ],
                    ),
                    onPressed: _openNotificationsScreen,
                  ),
                  SizedBox(width: 10),
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: AssetImage("assets/images/logo.png"),
                    backgroundColor: Colors.white,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ✅ Drawer Item Helper
  Widget _drawerItem(IconData icon, String title, int? index, [Widget? screen]) {
    return ListTile(
      leading: Icon(icon, color: Colors.green),
      title: Text(title),
      onTap: () {
        Navigator.pop(context); // ✅ Close Drawer
        if (index != null) {
          _onItemTapped(index); // ✅ Navigate via Bottom Navigation
        } else if (screen != null) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
        }
      },
    );
  }

  /// ✅ **Drawer Menu**
  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF006837), Color(0xFF10B981)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 40, color: Color(0xFF006837)),
                ),
                SizedBox(height: 10),
                Text(
                  "Hello, $_firstName $_lastName",
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          _drawerItem(Icons.home, "Home", 0),
          _drawerItem(Icons.calendar_today, "Agenda", 1),
          _drawerItem(Icons.mic, "Speakers", 2),
          _drawerItem(Icons.people, "Networking", 3),
          _drawerItem(Icons.notifications, "Notifications", 4),
          Divider(),
          _drawerItem(Icons.message, "Messages", null, MessageScreen()),
          _drawerItem(Icons.contacts, "Contacts", null, ContactsScreen()),
          _drawerItem(Icons.live_tv, "Live Feed", null, LiveFeedScreen()),
          _drawerItem(Icons.help, "Help Desk", null, HelpChatScreen()),
          _drawerItem(Icons.person, "Profile", null, ProfileScreen()),
          _drawerItem(Icons.settings, "Settings", null, SettingsScreen()),
          Divider(),
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red),
            title: Text("Logout"),
            onTap: _logout,
          ),
        ],
      ),
    );
  }

  /// ✅ **Ultra-Interactive Bottom Navigation Bar**
  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
        selectedItemColor: Color(0xFF006837),
        unselectedItemColor: Colors.grey[400],
        selectedFontSize: 14,
        unselectedFontSize: 12,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        backgroundColor: Colors.white,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            activeIcon: Icon(Icons.home, size: 28),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_rounded),
            activeIcon: Icon(Icons.calendar_today, size: 28),
            label: 'Agenda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.mic_rounded),
            activeIcon: Icon(Icons.mic, size: 28),
            label: 'Speakers',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_rounded),
            activeIcon: Icon(Icons.people, size: 28),
            label: 'Network',
          ),
          BottomNavigationBarItem(
            icon: Stack(
              children: [
                Icon(Icons.notifications_rounded),
                if (hasUnreadNotifications)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox(width: 6, height: 6),
                    ),
                  ),
              ],
            ),
            activeIcon: Icon(Icons.notifications, size: 28),
            label: 'Alerts',
          ),
        ],
      ),
    );
  }
}
