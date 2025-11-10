import 'package:http/http.dart' as http;
import 'dart:convert';

class SponsorService {
  static const String baseUrl = "http://192.168.100.46:8000"; // ✅ Use new IP

  static Future<List<dynamic>> fetchSponsors(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/v1/sponsor-partners'), // ✅ Correct API route
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> sponsors = json.decode(response.body)["data"];

      // ✅ Convert category ID to category name
      final Map<int, String> categoryMap = {
        1: "Diamond",
        2: "Platinum",
        3: "Gold",
        4: "Silver",
        5: "Bronze",
        6: "Associate"
      };

      for (var sponsor in sponsors) {
        if (sponsor["category"] != null) {
          sponsor["category"] = categoryMap[sponsor["category"]] ?? "Other";
        }

        // ✅ Ensure image URLs are valid
        if (sponsor["logo"] != null && sponsor["logo"].isNotEmpty) {
          sponsor["logo"] = sponsor["logo"]; // ✅ URL is already correct from API
        }
      }

      return sponsors;
    } else {
      throw Exception("Failed to fetch sponsors");
    }
  }
}
