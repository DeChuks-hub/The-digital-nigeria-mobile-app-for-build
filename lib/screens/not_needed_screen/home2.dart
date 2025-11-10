import 'package:flutter/material.dart';
import 'agenda_screen.dart';
import 'live_feed_screen.dart';
import 'message_screen.dart';
import 'exhibition_screen.dart';
import 'speaker_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// ✅ Static sponsor images stored in `assets/images/sponsors/`
  final List<String> sponsorImages = [
    "assets/images/sponsors/iPPG.png",
    "assets/images/sponsors/NLOG.png",
    "assets/images/sponsors/PRENUP.png",
    "assets/images/sponsors/TotalEnergies.png",
    "assets/images/sponsors/Shell.png",
    "assets/images/sponsors/ExxonMobile.png",
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/images/loginlogo.jpg"),
          fit: BoxFit.cover,
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            // ✅ Logo at the Top
            Padding(
              padding: EdgeInsets.only(top: 20),
              child: Image.asset("assets/images/logo.png", height: 80),
            ),
            SizedBox(height: 10),

            // ✅ Welcome Text Section (New Design)
            Padding(
              padding: EdgeInsets.only(top: 10),
              child: Column(
                children: [
                  Text(
                    "Welcome!",
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                  SizedBox(height: 5),
                  Text(
                    "Nigeria International",
                    style: TextStyle(fontSize: 25, color: Colors.green),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    "Energy Summit (NIES) 2025",
                    style: TextStyle(fontSize: 25, color: Colors.green),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 30),
                ],
              ),
            ),

            // ✅ Feature Boxes Section
            _buildFeatureGrid(),

            SizedBox(height: 20),

            // ✅ Lead Sponsors Section
            Text(
              "Lead Sponsors",
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue.shade800),
            ),
            SizedBox(height: 10),

            _buildSponsorGrid(),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  /// ✅ Sponsor Logos in a Single Line at the Bottom
  Widget _buildSponsorGrid() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal, // ✅ Make it scrollable in one line
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: sponsorImages.map((image) => Padding(
            padding: EdgeInsets.symmetric(horizontal: 5), // ✅ Small spacing
            child: _sponsorLogo(image),
          )).toList(),
        ),
      ),
    );
  }

  /// ✅ Display sponsor logos from assets (smaller & horizontal layout)
  Widget _sponsorLogo(String imagePath) {
    return Container(
      width: 70, // ✅ Adjusted for small inline logos
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 3,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(4.0),
        child: Image.asset(imagePath, fit: BoxFit.contain),
      ),
    );
  }

  /// ✅ Feature Grid with Boxes
  Widget _buildFeatureGrid() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: GridView(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, // ✅ 2 Boxes per row
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.2, // ✅ Adjusted box size
        ),
        children: [
          _featureBox(
            title: "Agenda",
            icon: Icons.calendar_today,
            color: Colors.blue.shade700,
            onTap: () => _navigateTo(context, AgendaScreen()),
          ),
          _featureBox(
            title: "Speakers",
            icon: Icons.mic,
            color: Colors.orange.shade700,
            onTap: () => _navigateTo(context, SpeakerScreen()),
          ),
          _featureBox(
            title: "Exhibition",
            icon: Icons.business,
            color: Colors.green.shade700,
            onTap: () => _navigateTo(context, ExhibitionScreen()),
          ),
          _featureBox(
            title: "Live Feed",
            icon: Icons.live_tv,
            color: Colors.grey.shade600,
            onTap: () => _navigateTo(context, LiveFeedScreen()),
          ),
        ],
      ),
    );
  }

  /// ✅ Individual Feature Box
  Widget _featureBox({required String title, required IconData icon, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              spreadRadius: 1,
            ),
          ],
        ),
        padding: EdgeInsets.all(15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.white),
            SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  /// ✅ Navigation Helper
  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }
}
