import 'package:http/http.dart';
import 'package:http/http.dart' as ApiService;

import '../services/api_service.dart';
import '../utils/token_manager.dart';

Future<void> debugAuth() async {
  final token = await TokenManager.getToken();
  print('---------------- AUTH DIAGNOSTICS ----------------');
  print('Stored token: ${token ?? "NULL"}');

  if (token != null) {
    print('Token (first 20 chars): ${token.substring(0, token.length > 20 ? 20 : token.length)}...');
  }

  try {
    print('Testing API with stored token...');
    final res = await ApiService.get('/api/v1/speakers' as Uri);
    print('✅ API responded with status: ${res.statusCode}');
    print('✅ Headers: ${res.headers}');
    print('✅ Body (first 200 chars): ${res.body.substring(0, res.body.length > 200 ? 200 : res.body.length)}');
  } catch (e) {
    print('❌ ERROR calling API with token: $e');
  }
  print('--------------------------------------------------');
}
