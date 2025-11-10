import 'package:flutter/material.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/token_manager.dart';  // ✅ Added TokenManager import
import '../widgets/app_layout.dart';
import 'home_screen.dart';

class ScanQRScreen extends StatefulWidget {
  @override
  _ScanQRScreenState createState() => _ScanQRScreenState();
}

class _ScanQRScreenState extends State<ScanQRScreen> {
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _scanQRCode(); // ✅ Auto-start scanning when the screen loads
  }

  /// ✅ Scan QR Code (Auto-starts on load)
  Future<void> _scanQRCode() async {
    if (_isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      String scannedQR = await FlutterBarcodeScanner.scanBarcode(
        "#ff6666", // Scanner overlay color
        "Cancel", // Cancel button text
        true, // Show flash icon
        ScanMode.QR, // QR Code mode
      );

      if (scannedQR != "-1") {
        _loginWithQRCode(scannedQR.trim()); // ✅ Remove spaces before sending
      } else {
        if (mounted) {
          setState(() => _isProcessing = false);
          Navigator.pop(context); // ✅ If canceled, go back to Login
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        _showError("QR Scan failed: $e");
        Navigator.pop(context); // ✅ Ensure smooth exit
      }
    }
  }

  /// ✅ Login with QR Code
  Future<void> _loginWithQRCode(String qrCode) async {
    try {
      print("🔍 Scanned QR Code: $qrCode");

      final response = await http.post(
        Uri.parse("https://btm.nigeriaenergysummit.com/api/v1/admin/login/qr"),
        body: jsonEncode({"qr_code": qrCode}),
        headers: {"Content-Type": "application/json"},
      );

      print("📝 API Response: ${response.statusCode} - ${response.body}");

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // ✅ Save token and user ID using TokenManager
        final token = responseData["token"];
        final userId = responseData["user"]["id"].toString();
        await TokenManager.saveToken(token, userId);
        
        // ✅ Save full user data (including qr_code, full_name, tier, etc.)
        await TokenManager.saveUserData(responseData["user"]);
        
        // ✅ Save email
        await TokenManager.saveEmail(responseData["user"]["email"]);

        // ✅ Confirm data is saved before navigating
        print("✅ User details saved in TokenManager");

        if (mounted) {
          // ✅ Clear navigation stack to prevent double navigation bars
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => AppLayout(initialIndex: 0)),
            (route) => false,  // Remove all previous routes
          );
        }
      } else {
        print("❌ Login failed: ${responseData['message']}");
        if (mounted) {
          _showError(responseData["message"] ?? "Login failed.");
        }
      }
    } catch (e) {
      print("🚨 Error connecting to server: $e");
      if (mounted) {
        _showError("Error connecting to server.");
      }
    }
  }

  /// ✅ Show Error Messages
  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message, style: TextStyle(color: Colors.white)),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // ✅ White Background for Clean UI
      body: Center(
        child: _isProcessing
            ? CircularProgressIndicator() // ✅ Show loading spinner when processing
            : Text("Scan QR Code to Login", style: TextStyle(fontSize: 16)),
      ),
    );
  }
}
