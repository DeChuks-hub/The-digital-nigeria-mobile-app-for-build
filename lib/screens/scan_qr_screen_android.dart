import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/token_manager.dart';  // ✅ Added TokenManager import
import '../widgets/app_layout.dart';  // ✅ Use AppLayout instead of HomeScreen
import 'home_screen.dart';

class ScanQRScreen extends StatefulWidget {
  @override
  _ScanQRScreenState createState() => _ScanQRScreenState();
}

class _ScanQRScreenState extends State<ScanQRScreen> {
  CameraController? _cameraController;
  late BarcodeScanner _barcodeScanner;
  bool _isProcessing = false;
  bool _isScanned = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _barcodeScanner = BarcodeScanner();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _barcodeScanner.close();
    super.dispose();
  }

  /// ✅ Initialize Camera
  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      _cameraController = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await _cameraController!.initialize();

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print("❌ Camera initialization error: $e");
    }
  }

  /// ✅ Capture Image and Scan QR Code
  Future<void> _captureAndScan() async {
    if (_isProcessing || _isScanned || _cameraController == null) return;

    try {
      _isProcessing = true;
      final XFile imageFile = await _cameraController!.takePicture();
      final String imagePath = imageFile.path;

      final InputImage inputImage = InputImage.fromFilePath(imagePath);
      final List<Barcode> barcodes = await _barcodeScanner.processImage(inputImage);

      if (barcodes.isNotEmpty) {
        _isScanned = true;
        String scannedQRCode = barcodes.first.rawValue!;
        print("🔍 Scanned QR Code: $scannedQRCode");

        // ✅ Send QR code to API for verification
        _verifyQRCode(scannedQRCode);
      }
    } catch (e) {
      print("❌ Error scanning QR code: $e");
    } finally {
      _isProcessing = false;
    }
  }

  /// ✅ Verify QR Code with API
  Future<void> _verifyQRCode(String qrCode) async {
    try {
      final response = await http.post(
        Uri.parse("https://btm.nigeriaenergysummit.com/api/v1/admin/login/qr"),
        body: jsonEncode({"qr_code": qrCode}),
        headers: {"Content-Type": "application/json"},
      );

      print("📝 API Response: ${response.statusCode} - ${response.body}");

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        // ✅ Save token and user ID using TokenManager
        final token = responseData["token"];
        final userId = responseData["user"]["id"].toString();
        await TokenManager.saveToken(token, userId);
        
        // ✅ Save full user data (including qr_code, full_name, tier, etc.)
        await TokenManager.saveUserData(responseData["user"]);
        
        // ✅ Save email
        await TokenManager.saveEmail(responseData["user"]["email"]);

        print("✅ User authenticated! Navigating to HomeScreen...");

        if (mounted) {
          // ✅ Clear navigation stack to prevent double navigation bars
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => AppLayout(initialIndex: 0)),
            (route) => false,  // Remove all previous routes
          );
        }
      } else {
        final errorData = jsonDecode(response.body);
        _showError(errorData["message"] ?? "Login failed.");
      }
    } catch (e) {
      print("🚨 Error connecting to server: $e");
      _showError("Error connecting to server.");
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
      appBar: AppBar(title: Text("Scan QR Code")),
      body: Stack(
        children: [
          if (_cameraController != null && _cameraController!.value.isInitialized)
            CameraPreview(_cameraController!),
          Center(
            child: ElevatedButton(
              onPressed: _captureAndScan,
              child: Text("Scan QR Code"),
            ),
          ),
        ],
      ),
    );
  }
}
