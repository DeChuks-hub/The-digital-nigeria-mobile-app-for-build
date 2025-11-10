import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/api_service_v2.dart';  // ✅ NEW: Production API Service
import '../utils/token_manager.dart';
import '../widgets/app_layout.dart';
import 'home_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class ScanQRScreen extends StatefulWidget {
  @override
  _ScanQRScreenState createState() => _ScanQRScreenState();
}

class _ScanQRScreenState extends State<ScanQRScreen> {
  bool _isProcessing = false;
  String? _lastScannedCode;  // ✅ Track last scanned code to prevent duplicates
  bool _scannerPaused = false;  // ✅ NEW: Pause scanner after successful scan
  String? _detectedCode;  // ✅ Show what code is being detected in real-time
  
  // ✅ Configure scanner to detect ALL barcode formats for better compatibility
  MobileScannerController cameraController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,  // Better accuracy
    facing: CameraFacing.back,  // Use back camera
    torchEnabled: false,
    returnImage: false,  // Don't need image, just the code
    formats: [
      BarcodeFormat.qrCode,      // QR codes (primary)
      BarcodeFormat.code128,     // Common 1D barcode
      BarcodeFormat.code39,      // Another common format
      BarcodeFormat.ean13,       // Product barcodes
      BarcodeFormat.ean8,        // Smaller product barcodes
      BarcodeFormat.dataMatrix,  // 2D barcodes
      BarcodeFormat.aztec,       // Aztec codes
      BarcodeFormat.pdf417,      // PDF417 codes
    ],
  );

  @override
  void initState() {
    super.initState();
    print("📷 QR Scanner initialized with enhanced detection");
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }

  /// Validate if QR code is a valid user QR code (not a URL or random barcode)
  bool _isValidUserQRCode(String qrCode) {
    // Filter out URLs
    if (qrCode.startsWith('http://') || qrCode.startsWith('https://') || qrCode.startsWith('www.')) {
      print('REJECTED: QR code is a URL - $qrCode');
      return false;
    }
    
    // Filter out very short codes (likely product barcodes)
    // Allow 4+ characters for numeric codes, 5+ for alphanumeric
    if (qrCode.length < 4) {
      print('REJECTED: QR code too short (${qrCode.length} chars) - $qrCode');
      return false;
    }
    
    // Filter out very long codes (likely not user QR codes)
    if (qrCode.length > 100) {
      print('REJECTED: QR code too long (${qrCode.length} chars)');
      return false;
    }
    
    // Accept numeric codes (user IDs)
    if (RegExp(r'^\d+$').hasMatch(qrCode)) {
      print('ACCEPTED: Numeric QR code (likely user ID) - $qrCode');
      return true;
    }
    
    // Accept UUID format
    if (RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$').hasMatch(qrCode)) {
      print('ACCEPTED: UUID format QR code - $qrCode');
      return true;
    }
    
    // Accept alphanumeric codes (4-50 chars) that don't contain special URL characters
    if (RegExp(r'^[a-zA-Z0-9_-]{4,50}$').hasMatch(qrCode)) {
      print('ACCEPTED: Alphanumeric QR code - $qrCode');
      return true;
    }
    
    print('UNCERTAIN: QR code format not recognized - $qrCode');
    print('Attempting login anyway...');
    return true; // Allow uncertain codes to try
  }

  /// Login with QR Code (called when barcode is detected)
  Future<void> _loginWithQRCode(String qrCode) async {
    print("=======================================");
    print("QR CODE DETECTED");
    print("Scanned Value: '$qrCode'");
    print("Length: ${qrCode.length} characters");
    print("Is Numeric: ${RegExp(r'^\d+$').hasMatch(qrCode)}");
    print("Is UUID: ${RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$').hasMatch(qrCode)}");
    print("Is Token-like: ${qrCode.length > 20}");
    
    // VALIDATE QR CODE FIRST - Filter out URLs and invalid codes
    if (!_isValidUserQRCode(qrCode)) {
      print("REJECTED: QR CODE VALIDATION FAILED - Ignoring this code");
      print("=======================================");
      
      // Show visual feedback
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.warning, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Invalid QR code (URL detected). Please scan a user QR code.',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
        
        // Reset detection state so user can scan another code
        setState(() {
          _detectedCode = null;
        });
      }
      
      return; // Exit without processing
    }
    
    print("=======================================");
    
    // Skip if already processing or scanner is paused
    if (_isProcessing || _scannerPaused) {
      print("SKIPPED: Already processing or scanner paused");
      return;
    }
    
    // Prevent scanning the same code twice
    if (_lastScannedCode == qrCode) {
      print("SKIPPED: Same code as last scan");
      return;
    }

    setState(() {
      _isProcessing = true;
      _scannerPaused = true;  // Pause scanner immediately
      _lastScannedCode = qrCode;  // Remember this code
    });
    
    // Stop the camera to prevent further scans
    await cameraController.stop();

    try {
      print(">> Attempting QR Login with Production API...");

      // ✅ Use NEW ApiServiceV2 for production endpoints
      final response = await ApiServiceV2().qrLogin(qrCode: qrCode);

      print(">> Full API Response:");
      print(response);

      if (response['success'] == true) {
        print("SUCCESS: LOGIN SUCCESSFUL!");
        
        // Extract token and user data from response
        final token = response['data']['token'];
        final user = response['data']['user'];
        final userId = user['id'].toString();
        
        // Save token
        await TokenManager.saveToken(token, userId);
        
        // Save full user data
        await TokenManager.saveUserData(user);
        
        // Save email if available
        if (user['email'] != null && user['email'].toString().isNotEmpty) {
          await TokenManager.saveEmail(user['email']);
        }

        print("SUCCESS: User data saved successfully");
        print("User: ${user['full_name']} | Tier: ${user['tier']} | QR: ${user['qr_code']}");

        if (mounted) {
          // Build welcome name from available fields (API uses 'firstname' and 'lastname')
          String welcomeName = 'Guest';
          if (user['full_name'] != null && user['full_name'].toString().isNotEmpty) {
            welcomeName = user['full_name'].toString();
          } else {
            final firstName = user['firstname']?.toString() ?? user['first_name']?.toString() ?? '';
            final lastName = user['lastname']?.toString() ?? user['last_name']?.toString() ?? '';
            if (firstName.isNotEmpty || lastName.isNotEmpty) {
              welcomeName = '$firstName $lastName'.trim();
            }
          }
          
          print('Welcome message: $welcomeName');
          
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Welcome $welcomeName!',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.only(bottom: 80, left: 16, right: 16), // Position above bottom nav
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );

          // ✅ Navigate to home and clear all previous routes to prevent double navigation bars
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => AppLayout(initialIndex: 0)),
            (route) => false,  // Remove all previous routes
          );
        }
      } else {
        print("FAILED: QR LOGIN FAILED!");
        print("ERROR: ${response['message']}");
        print("Response Data: ${response['data']}");
        print("=======================================");
        
        if (mounted) {
          _showError(response['message'] ?? 'QR login failed. Please try again.');
          
          // Re-enable scanner on error so user can try again
          setState(() {
            _scannerPaused = false;
            _lastScannedCode = null;  // Clear last scanned code
          });
          await cameraController.start();  // Restart camera
        }
      }
    } catch (e) {
      print("EXCEPTION DURING QR LOGIN!");
      print("ERROR: $e");
      print("Error Type: ${e.runtimeType}");
      print("=======================================");
      if (mounted) {
        _showError("Error connecting to server. Please check your internet connection.");
        
        // ✅ Re-enable scanner on error so user can try again
        setState(() {
          _scannerPaused = false;
          _lastScannedCode = null;  // Clear last scanned code
        });
        await cameraController.start();  // Restart camera
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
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

  /// ✅ Manual QR Code Input Dialog (fallback if camera doesn't work)
  void _showManualInputDialog() {
    final TextEditingController codeController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.keyboard, color: Colors.blue),
            SizedBox(width: 12),
            Text('Enter QR Code'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'If the camera isn\'t detecting your QR code, you can enter the code manually:',
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
            SizedBox(height: 16),
            TextField(
              controller: codeController,
              decoration: InputDecoration(
                labelText: 'QR Code',
                hintText: 'Enter your QR code',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.qr_code),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final code = codeController.text.trim();
              if (code.isNotEmpty) {
                Navigator.pop(context);
                print('📝 Manual code entry: $code');
                _loginWithQRCode(code);
              }
            },
            child: Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Scan QR Code'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.keyboard),
            tooltip: 'Enter code manually',
            onPressed: _showManualInputDialog,
          ),
          IconButton(
            icon: Icon(Icons.flash_on),
            onPressed: () => cameraController.toggleTorch(),
          ),
          IconButton(
            icon: Icon(Icons.flip_camera_android),
            onPressed: () => cameraController.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              print("📷 Camera detected ${barcodes.length} barcode(s)");
              
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  final String code = barcode.rawValue!;
                  
                  // ✅ Update UI to show detected code in real-time
                  if (mounted && _detectedCode != code) {
                    setState(() {
                      _detectedCode = code;
                    });
                  }
                  
                  print('📸 Barcode detected: $code (Type: ${barcode.type}, Format: ${barcode.format})');
                  _loginWithQRCode(code);
                  break; // Process only the first barcode
                } else {
                  print('⚠️ Barcode detected but rawValue is null');
                }
              }
            },
          ),
          
          // ✅ Scanning frame overlay for better visibility
          Center(
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                border: Border.all(
                  color: _isProcessing ? Colors.orange : Colors.green,
                  width: 3,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          
          // Show detected code in real-time
          if (_detectedCode != null && !_isProcessing)
            Positioned(
              top: 100,
              left: 0,
              right: 0,
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 20),
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Icon(Icons.qr_code_scanner, color: Colors.white, size: 30),
                    SizedBox(height: 8),
                    Text(
                      'Detected Code:',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      _detectedCode!.length > 40 
                        ? '${_detectedCode!.substring(0, 40)}...' 
                        : _detectedCode!,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontFamily: 'monospace',
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          
          // Overlay with instructions
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              color: Colors.black87,
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _detectedCode != null ? Icons.check_circle : Icons.qr_code_2,
                    color: _detectedCode != null ? Colors.green : Colors.white,
                    size: 40,
                  ),
                  SizedBox(height: 12),
                  Text(
                    _detectedCode != null 
                      ? 'Code detected! Processing...'
                      : 'Position the QR code inside the green frame',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Make sure the QR code is clear and well-lit',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          // Loading overlay
          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
