import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  static const String loginUrl = "https://btm.nigeriaenergysummit.com/api/v1/admin/login/qr";

  static Future<String?> loginWithQRCode(String qrToken) async {
    final response = await http.post(
      Uri.parse(loginUrl),
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json"
      },
      body: jsonEncode({"test123456": qrToken}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["token"]; // Return token for future API requests
    } else {
      throw Exception("Login failed: ${response.body}");
    }
  }
}
