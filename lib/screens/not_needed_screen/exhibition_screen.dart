import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io';
import 'package:flutter/services.dart';

class ExhibitionScreen extends StatefulWidget {
  @override
  _ExhibitionScreenState createState() => _ExhibitionScreenState();
}

class _ExhibitionScreenState extends State<ExhibitionScreen> {
  String? _pdfFilePath;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    final String assetPath = "assets/exhibition_floor.pdf"; // Your PDF file
    final ByteData data = await rootBundle.load(assetPath);
    final List<int> bytes = data.buffer.asUint8List();

    final Directory tempDir = await getTemporaryDirectory();
    final File tempFile = File("${tempDir.path}/exhibition_floor.pdf");

    await tempFile.writeAsBytes(bytes, flush: true);

    setState(() {
      _pdfFilePath = tempFile.path;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Exhibition Floor Plan")),
      body: _pdfFilePath == null
          ? Center(child: CircularProgressIndicator()) // Show loading indicator while copying PDF
          : PDFView(
        filePath: _pdfFilePath!,
        enableSwipe: true,
        swipeHorizontal: false,
        autoSpacing: true,
        pageFling: true,
      ),
    );
  }
}
