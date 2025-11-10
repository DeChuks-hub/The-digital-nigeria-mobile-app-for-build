import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class NetworkImageLoader extends StatefulWidget {
  final String imageUrl;
  final BoxFit fit;
  final double width;
  final double height;

  const NetworkImageLoader({
    Key? key,
    required this.imageUrl,
    this.fit = BoxFit.contain,
    this.width = 80,
    this.height = 40,
  }) : super(key: key);

  @override
  _NetworkImageLoaderState createState() => _NetworkImageLoaderState();
}

class _NetworkImageLoaderState extends State<NetworkImageLoader> {
  Uint8List? _imageBytes;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchImage();
  }

  Future<void> _fetchImage() async {
    try {
      // Include an Accept header for image/png (adjust if necessary)
      final response = await http.get(
        Uri.parse(widget.imageUrl),
        headers: {'Accept': 'image/png'},
      );
      if (response.statusCode == 200) {
        setState(() {
          _imageBytes = response.bodyBytes;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = "Error: ${response.statusCode}";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
      debugPrint("NetworkImageLoader error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_errorMessage != null) {
      debugPrint("NetworkImageLoader error: $_errorMessage");
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: const Icon(
          Icons.image_not_supported,
          size: 50,
          color: Colors.grey,
        ),
      );
    }
    return Image.memory(
      _imageBytes!,
      fit: widget.fit,
      width: widget.width,
      height: widget.height,
    );
  }
}
