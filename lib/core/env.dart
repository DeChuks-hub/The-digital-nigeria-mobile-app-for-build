import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  static String get apiBase   => dotenv.env['API_BASE_URL']!.replaceFirst(RegExp(r'/$'), '');
  static String get assetBase => (dotenv.env['ASSET_BASE_URL'] ?? dotenv.env['API_BASE_URL']!)
      .replaceFirst(RegExp(r'/$'), '');
}

