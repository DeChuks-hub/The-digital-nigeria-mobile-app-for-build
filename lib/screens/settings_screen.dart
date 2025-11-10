import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen_qr_only.dart'; // ✅ QR-ONLY login screen

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with SingleTickerProviderStateMixin {
  // Colors - Tailwind CSS inspired
  final Color primary = Color(0xFF006837);
  final Color primaryLight = Color(0xFF10B981);
  final Color accent = Color(0xFFD4AF37);
  final Color dark = Color(0xFF111827);
  final Color lightGray = Color(0xFFF3F4F6);
  final Color mediumGray = Color(0xFF6B7280);
  final Color pureWhite = Color(0xFFFFFFFF);

  // User Data
  String _firstName = "Guest";
  String _lastName = "";
  String _company = "Digital Nigeria 2025";
  String _email = "guest@digitalnigeria.com";
  String _photoUrl = "";

  // Settings State
  bool _isNetworkingVisible = true;
  bool _isDarkMode = false;
  bool _sessionReminders = true;
  bool _isLoading = true;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadSettings();
    
    _animationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _firstName = prefs.getString('user_firstname') ?? 'Guest';
      _lastName = prefs.getString('user_lastname') ?? '';
      _company = prefs.getString('user_company') ?? 'Digital Nigeria 2025';
      _email = prefs.getString('user_email') ?? 'guest@digitalnigeria.com';
      _photoUrl = prefs.getString('user_photo') ?? '';
      _isLoading = false;
    });
  }

  Future<void> _loadSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _isNetworkingVisible = prefs.getBool('networking_visible') ?? true;
      _isDarkMode = prefs.getBool('dark_mode') ?? false;
      _sessionReminders = prefs.getBool('session_reminders') ?? true;
    });
  }

  Future<void> _saveSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('networking_visible', _isNetworkingVisible);
    await prefs.setBool('dark_mode', _isDarkMode);
    await prefs.setBool('session_reminders', _sessionReminders);
  }

  Future<void> _logout() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.logout, color: Colors.red),
              SizedBox(width: 12),
              Text(
                "Confirm Logout",
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          content: Text(
            "Are you sure you want to log out? You'll need to sign in again to access the event.",
            style: GoogleFonts.inter(fontSize: 16, color: mediumGray),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Cancel",
                style: GoogleFonts.inter(
                  color: mediumGray,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreenQROnly()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: Text(
                "Logout",
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _isDarkMode 
            ? [Color(0xFF1F2937), Color(0xFF111827)]
            : [lightGray, pureWhite],
        ),
      ),
      child: _isLoading
          ? Center(child: CircularProgressIndicator(color: primary))
          : FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: SingleChildScrollView(
                  physics: BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      _buildProfileHeader(),
                      SizedBox(height: 24),
                      _buildSettingsSection(),
                      SizedBox(height: 24),
                      _buildLogoutButton(),
                      SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      margin: EdgeInsets.all(20),
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primary, primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.3),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Profile Photo
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: pureWhite, width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 15,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 50,
              backgroundColor: pureWhite,
              backgroundImage: _photoUrl.isNotEmpty ? NetworkImage(_photoUrl) : null,
              child: _photoUrl.isEmpty
                  ? Icon(Icons.person, size: 50, color: primary)
                  : null,
            ),
          ),
          SizedBox(height: 16),
          // User Name
          Text(
            "$_firstName $_lastName",
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: pureWhite,
            ),
          ),
          SizedBox(height: 4),
          // Company
          Text(
            _company,
            style: GoogleFonts.inter(
              fontSize: 16,
              color: pureWhite.withOpacity(0.9),
            ),
          ),
          SizedBox(height: 4),
          // Email
          Text(
            _email,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: pureWhite.withOpacity(0.8),
            ),
          ),
          SizedBox(height: 20),
          // Edit Profile Button
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Profile editing coming soon!'),
                  backgroundColor: primary,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              );
            },
            icon: Icon(Icons.edit, size: 18),
            label: Text(
              'Edit Profile',
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: pureWhite,
              foregroundColor: primary,
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: _isDarkMode ? Color(0xFF1F2937) : pureWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Settings',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _isDarkMode ? pureWhite : dark,
              ),
            ),
          ),
          Divider(height: 1, color: _isDarkMode ? Color(0xFF374151) : lightGray),
          _buildSettingTile(
            icon: Icons.visibility,
            title: 'Networking Visibility',
            subtitle: 'Show my profile in the Networking screen',
            value: _isNetworkingVisible,
            onChanged: (bool value) {
              setState(() {
                _isNetworkingVisible = value;
              });
              _saveSettings();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    value 
                      ? '✅ You are now visible in Networking' 
                      : '🔒 You are hidden from Networking',
                  ),
                  backgroundColor: primary,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              );
            },
          ),
          Divider(height: 1, color: _isDarkMode ? Color(0xFF374151) : lightGray),
          _buildSettingTile(
            icon: Icons.dark_mode,
            title: 'Dark Mode',
            subtitle: 'Toggle dark theme for the app',
            value: _isDarkMode,
            onChanged: (bool value) {
              setState(() {
                _isDarkMode = value;
              });
              _saveSettings();
              // Trigger app-wide theme change
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    value 
                      ? '🌙 Dark mode enabled' 
                      : '☀️ Light mode enabled',
                  ),
                  backgroundColor: primary,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              );
            },
          ),
          Divider(height: 1, color: _isDarkMode ? Color(0xFF374151) : lightGray),
          _buildSettingTile(
            icon: Icons.notifications_active,
            title: 'Session Reminders',
            subtitle: 'Get notifications for starred sessions',
            value: _sessionReminders,
            onChanged: (bool value) {
              setState(() {
                _sessionReminders = value;
              });
              _saveSettings();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    value 
                      ? '🔔 Session reminders enabled' 
                      : '🔕 Session reminders disabled',
                  ),
                  backgroundColor: primary,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: value 
          ? primary.withOpacity(0.05) 
          : (_isDarkMode ? Color(0xFF1F2937) : pureWhite),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: value ? primary.withOpacity(0.1) : (_isDarkMode ? Color(0xFF374151) : lightGray),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: value ? primary : mediumGray,
              size: 24,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _isDarkMode ? pureWhite : dark,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: mediumGray,
                  ),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 1.1,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeColor: primary,
              activeTrackColor: primaryLight.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _logout,
        icon: Icon(Icons.logout, size: 20),
        label: Text(
          'Logout',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: pureWhite,
          padding: EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
          shadowColor: Colors.red.withOpacity(0.4),
        ),
      ),
    );
  }
}
