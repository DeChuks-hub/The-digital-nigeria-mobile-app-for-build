import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../screens/home_screen.dart';
import '../screens/message_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/contacts_screen.dart';
import '../screens/login_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/agenda_screen.dart';
import '../screens/live_feed_screen.dart';
import '../screens/speaker_screen.dart';
import '../screens/exhibition_screen.dart';
import '../screens/help_chat_screen.dart';

class AppLayout extends StatefulWidget {
  @override
  _AppLayoutState createState() => _AppLayoutState();
}

class _AppLayoutState extends State<AppLayout> {
  int _selectedIndex = 0;
  String _firstName = "User";
  String _lastName = "";
  bool _isLoading = true;
  bool hasUnreadNotifications = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  /// ✅ Updated _screens List to Match Navigation
  final List<Widget> _screens = [
    HomeScreen(),
    MessageScreen(),
    ContactsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadUserDetails();
    _checkUnreadNotifications();
  }

  Future<void> _loadUserDetails() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _firstName = prefs.getString('user_firstname') ?? "User";
      _lastName = prefs.getString('user_lastname') ?? "";
      _isLoading = false;
    });
  }

  Future<void> _checkUnreadNotifications() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool unread = prefs.getBool("has_unread_notifications") ?? false;
    setState(() {
      hasUnreadNotifications = unread;
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (_scaffoldKey.currentState!.isDrawerOpen) {
      Navigator.of(context).pop(); // ✅ This forces the drawer to close
    }
  }


  void _openNotificationsScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => NotificationsScreen()),
    );
  }

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Logout"),
          content: Text("Are you sure you want to log out?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => LoginScreen()),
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

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_selectedIndex != 0) {
          setState(() {
            _selectedIndex = 0;
          });
          return false;
        }
        return true;
      },
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          title: _isLoading ? Text("Loading...") : Text("Welcome, $_firstName $_lastName"),
          backgroundColor: Colors.green,
          leading: _selectedIndex == 0
              ? null
              : IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () {
              setState(() {
                _selectedIndex = 0;
              });
            },
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.notifications, color: Colors.white),
              onPressed: () {
                _openNotificationsScreen(context);
              },
            ),
          ],
        ),

        /// ✅ Background Watermark + Screens
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                "assets/images/homewatermark2.jpg",
                fit: BoxFit.cover,
                opacity: AlwaysStoppedAnimation(0.5), // ✅ Transparent Watermark
              ),
            ),
            _screens[_selectedIndex],
          ],
        ),

        /// ✅ **Drawer is Always Visible**
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: Colors.green),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundImage: AssetImage("assets/images/default_user.png"),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Welcome, $_firstName $_lastName",
                      style: TextStyle(
                          color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              _drawerItem(Icons.home, "Home", 0),
              _drawerItem(Icons.message, "Messages", 1),
              _drawerItem(Icons.contacts, "Contacts", 2),
              _drawerItem(Icons.person, "Profile", 3),
              Divider(),
              _drawerItem(Icons.schedule, "Agenda", null, AgendaScreen()),
              _drawerItem(Icons.live_tv, "Live Feed", null, LiveFeedScreen()),
              _drawerItem(Icons.mic, "Speakers", null, SpeakerScreen()),
              _drawerItem(Icons.map, "Exhibition", null, ExhibitionScreen()),
              _drawerItem(Icons.help, "Help Desk", null, HelpChatScreen()),
              Divider(),
              ListTile(
                leading: Icon(Icons.logout, color: Colors.red),
                title: Text("Logout"),
                onTap: () => _logout(context),
              ),
            ],
          ),
        ),

        /// ✅ **Fixed Bottom Navigation**
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.green,
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.white,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          items: [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.message), label: 'Messages'),
            BottomNavigationBarItem(icon: Icon(Icons.contacts), label: 'Contacts'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, int? index, [Widget? screen]) {
    return ListTile(
      leading: Icon(icon, color: Colors.green),
      title: Text(title),
      onTap: () {
        Navigator.of(context).pop(); // ✅ Close the drawer before navigation

        if (index != null) {
          _onItemTapped(index);
        } else if (screen != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => screen),
          );
        }
      },
    );
  } // ✅ Ensure this closing bracket exists!

}
