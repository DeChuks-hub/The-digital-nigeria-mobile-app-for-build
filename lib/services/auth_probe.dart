import 'api_client.dart';

class AuthProbe {
  /// Hit an endpoint that returns the current user or any protected resource.
  /// Adjust the path to your API (e.g. /api/me)
  static Future<void> probe() async {
    final res = await ApiClient.get('/api/me');
    final data = ApiClient.decodeJson(res);

    if (res.statusCode == 200) {
      // ignore: avoid_print
      print('✅ Token OK. /api/me => $data');
    } else {
      // ignore: avoid_print
      print('❌ Token failed. Status ${res.statusCode}. Data: $data');
    }
  }
}
