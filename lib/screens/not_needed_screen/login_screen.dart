import 'package:flutter/material.dart';
import 'register_screen.dart'; // Import your register screen
import 'scan_qr_screen.dart'; // Import QR scan screen

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String currentStep = "login"; // Tracks button state
  TextEditingController tokenController = TextEditingController();

  /// ✅ QR Code Login (Scan Badge to Login)
  Future<void> _loginWithQR() async {
    // Navigate to dedicated QR scanning screen
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ScanQRScreen()),
    );
  }

  /// ✅ Update Button State Based on User Selection
  void _updateStep(String step) {
    setState(() {
      currentStep = step;
    });
  }

  /// ✅ Show Token Input Dialog
  void _showTokenInputDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.black,
          title: Text("Enter Token", style: TextStyle(color: Colors.greenAccent)),
          content: TextField(
            controller: tokenController,
            decoration: InputDecoration(
              hintText: "Enter your token",
              hintStyle: TextStyle(color: Colors.white54),
            ),
            style: TextStyle(color: Colors.white),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: TextStyle(color: Colors.redAccent)),
            ),
            TextButton(
              onPressed: () {
                // Implement token validation logic
                Navigator.pop(context);
                _updateStep("proceed_with_token");
              },
              child: Text("Submit", style: TextStyle(color: Colors.blueAccent)),
            ),
          ],
        );
      },
    );
  }

  /// ✅ Navigate to Register Screen
  void _navigateToRegister(String category, double price) {
    String token = tokenController.text.isNotEmpty ? tokenController.text : ""; // Placeholder token for now

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RegisterScreen(
          category: category,
          tokenCode: token,
          price: price,
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// ✅ Background Image
          Positioned.fill(
            child: Image.asset(
              "assets/images/loginbackground.jpg",
              fit: BoxFit.cover,
            ),
          ),

          /// ✅ Buttons Positioned Over Background
          Positioned(
            left: 20,
            right: 20,
            bottom: 320, // Adjust to position the buttons as needed
            child: Column(
              children: _buildButtons(),
            ),
          ),
        ],
      ),
    );
  }

  /// ✅ Dynamic Button List
  List<Widget> _buildButtons() {
    switch (currentStep) {
      case "login":
        return [
          _customButton("Scan Badge to Login", _loginWithQR),
          _customButton("Register", () => _updateStep("register_options")),
        ];
      case "register_options":
        return [
          _customButton("Register with Token", _showTokenInputDialog),
          _customButton("Register Without Token", () => _updateStep("select_category")),
          _customButton("Back", () => _updateStep("login"), color: Colors.redAccent),
        ];
      case "select_category":
        return [
          _customButton("VIP - \₦500,000", () => _navigateToRegister("VIP", 500000.0)),
          _customButton("Delegate - \₦150,000", () => _navigateToRegister("Delegate", 150000.0)),
          _customButton("Visitor - \₦10,000", () => _navigateToRegister("Visitor", 10000.0)),
          _customButton("Back", () => _updateStep("register_options"), color: Colors.redAccent),
        ];

      case "proceed_with_token":
        return [
          _customButton("Proceed", () => _navigateToRegister("Token User", 0.0)), // Default price 0 for now
          _customButton("Back", () => _updateStep("register_options"), color: Colors.redAccent),
        ];

      default:
        return [];
    }
  }

  /// ✅ Custom Button Widget
  Widget _customButton(String text, VoidCallback onPressed, {Color color = Colors.grey}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4), // Square shape
          ),
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
        child: Text(text, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }
}
