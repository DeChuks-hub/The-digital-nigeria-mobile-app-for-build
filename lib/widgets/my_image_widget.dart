import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MyImageWidget extends StatefulWidget {
  final String imageName;

  const MyImageWidget({Key? key, required this.imageName}) : super(key: key);

  @override
  _MyImageWidgetState createState() => _MyImageWidgetState();
}

class _MyImageWidgetState extends State<MyImageWidget> {
  late Future<Uint8List?> _imageData;

  @override
  void initState() {
    super.initState();
    _imageData = _loadImage();
  }

  Future<Uint8List?> _loadImage() async {
    if (kIsWeb) {
      try {
        String host = _getHost();
        String imageUrl = 'http://$host:8000/storage/${widget.imageName}';
        final response = await http.get(Uri.parse(imageUrl));
        if (response.statusCode == 200) {
          return response.bodyBytes;
        } else {
          throw Exception('Failed to load image: ${response.statusCode}'); // Throw an exception
        }
      } catch (e) {
        print('Error loading image: $e');
        throw Exception('Failed to load image: $e'); // Throw an exception
      }
    }
    return null;
  }

  String _getHost() {
    if (kIsWeb) {
      return '127.0.0.1'; // Web
    } else if (Platform.isAndroid) {
      return '10.0.2.2'; // Android emulator
    } else if (Platform.isIOS) {
      // Check if it's a physical device
      if (Platform.isIOS && !kIsWeb) {
        // Replace with your development machine's IP address
        return 'YOUR_DEVELOPMENT_MACHINE_IP';
      }
      return '127.0.0.1'; // iOS simulator
    } else {
      return '127.0.0.1'; // Other platforms
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return FutureBuilder<Uint8List?>(
        future: _imageData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError || snapshot.data == null) {
            print('Error loading image: ${snapshot.error}');
            return Icon(Icons.error);
          } else {
            return Image.memory(snapshot.data!);
          }
        },
      );
    } else {
      String host = _getHost();
      String imageUrl = 'http://$host:8000/storage/${widget.imageName}';
      return Image.network(
        imageUrl,
        loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                  : null,
            ),
          );
        },
        errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
          print('Error loading image: $error');
          return Icon(Icons.error);
        },
      );
    }
  }
}