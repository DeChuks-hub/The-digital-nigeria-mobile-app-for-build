import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/app_layout.dart';
import 'home_screen.dart';
import 'MLKitQRScannerScreen.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String appVersion = "Loading...";

  @override
  void initState() {
    super.initState();
    _getAppVersion();
    _checkExistingLogin();
  }

  /// ✅ Get App Version
  Future<void> _getAppVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      appVersion = "Version ${packageInfo.version}";
    });
  }

  /// ✅ Check if User is Already Logged In
  Future<void> _checkExistingLogin() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? loginTimestamp = prefs.getInt("login_timestamp");

    if (loginTimestamp != null) {
      int now = DateTime.now().millisecondsSinceEpoch;
      int oneMonthMillis = 30 * 24 * 60 * 60 * 1000;

      if (now - loginTimestamp < oneMonthMillis) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => AppLayout(initialIndex: 0)),
        );
      } else {
        await prefs.clear();
      }
    }
  }

  /// ✅ Guest Login
  Future<void> loginAsGuest() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("auth_token", "guest");
    await prefs.setString("user_name", "Guest User");
    await prefs.setInt("login_timestamp", DateTime.now().millisecondsSinceEpoch);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => AppLayout(initialIndex: 0)),
    );
  }

  /// ✅ QR Code Login (ML Kit Scanner)
  Future<void> _loginWithQR() async {
    final scannedData = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MLKitQRScannerScreen()),
    );

    if (scannedData != null) {
      // Process scanned QR Code (API call or login action)
      print("Scanned QR Code: $scannedData");
      // Add further processing if needed
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/loginlogo.jpg"), // ✅ Background image
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(height: 40),

              // ✅ Logo at the Top
              Image.asset("assets/images/logo.png", width: 150),
              SizedBox(height: 20),

              // ✅ Welcome Message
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

              // ✅ Buttons
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  children: [
                    // ✅ Scan QR Code Button
                    ElevatedButton.icon(
                      onPressed: _loginWithQR,
                      icon: Icon(Icons.qr_code_scanner, color: Colors.white),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                      ),
                      label: Column(
                        children: [
                          Text("Scan QR Code", style: TextStyle(fontSize: 16, color: Colors.white)),
                          Text("Login with the QR code on your badge", style: TextStyle(fontSize: 12, color: Colors.white70)),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),

                    // ✅ Guest Login Button
                    ElevatedButton(
                      onPressed: loginAsGuest,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                      ),
                      child: Column(
                        children: [
                          Text("Guest Login", style: TextStyle(fontSize: 16, color: Colors.white)),
                          Text("Login as a guest", style: TextStyle(fontSize: 12, color: Colors.white70)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Spacer(),

              // ✅ Convener & NNPC Logos
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset("assets/images/Convener.png", height: 50),
                  SizedBox(width: 23),
                  Image.asset("assets/images/nnpc.png", height: 50),
                ],
              ),
              SizedBox(height: 20),

              // ✅ Powered By Brevity Anderson Footer
              Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Powered by ", style: TextStyle(fontSize: 12, color: Colors.grey)),
                    Image.asset("assets/images/brevity_logo.png", height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
