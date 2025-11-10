import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';

class MLKitQRScannerScreen extends StatefulWidget {
  @override
  _MLKitQRScannerScreenState createState() => _MLKitQRScannerScreenState();
}

class _MLKitQRScannerScreenState extends State<MLKitQRScannerScreen> {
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
        Navigator.pop(context, barcodes.first.rawValue);
      }
    } catch (e) {
      print("❌ Error scanning QR code: $e");
    } finally {
      _isProcessing = false;
    }
  }

  /// ✅ Implement `build()` method
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("QR Scanner")),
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
