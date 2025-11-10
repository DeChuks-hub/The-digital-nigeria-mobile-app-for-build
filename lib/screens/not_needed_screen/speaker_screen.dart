import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/token_manager.dart';
import '../widgets/app_layout.dart';
import 'speaker_detail_screen.dart';

class SpeakerScreen extends StatefulWidget {
  @override
  _SpeakerScreenState createState() => _SpeakerScreenState();
}

class _SpeakerScreenState extends State<SpeakerScreen> {
  List<Map<String, dynamic>> allSpeakers = [];
  List<Map<String, dynamic>> displayedSpeakers = [];
  String searchQuery = "";
  int currentPage = 0;
  final int itemsPerPage = 10;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCachedSpeakers(); // ✅ Load from cache first, then fetch if needed
  }

  /// ✅ Load Cached Speakers
  Future<void> _loadCachedSpeakers() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? cachedSpeakers = prefs.getString("cached_speakers");

    if (cachedSpeakers != null) {
      setState(() {
        allSpeakers = List<Map<String, dynamic>>.from(json.decode(cachedSpeakers));
        _updateDisplayedSpeakers(); // ✅ Update paginated speakers
        isLoading = false;
      });
    } else {
      fetchSpeakers(); // ✅ Fetch from API if no cache exists
    }
  }

  /// ✅ Save Speakers to Cache
  Future<void> _cacheSpeakers() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("cached_speakers", json.encode(allSpeakers));
  }

  /// ✅ Fetch Speakers from API
  Future<void> fetchSpeakers() async {
    try {
      String? token = await TokenManager.getToken();
      if (token == null) throw Exception("No authentication token found.");

      final response = await http.get(
        Uri.parse('https://btm.nigeriaenergysummit.com/api/v1/speakers'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body)['data'];
        setState(() {
          allSpeakers = data.map<Map<String, dynamic>>((speaker) {
            return {
              "id": speaker['id'].toString(), // ✅ Convert to String
              "name": "${speaker['firstname'] ?? ''} ${speaker['lastname'] ?? ''}".trim(),
              "title": speaker['postion']?.toString() ?? "Unknown Position",
              "organisation": speaker['organisation']?.toString() ?? "Unknown Organisation",
              "bio": speaker['bio']?.toString() ?? "No bio available.",
              "image": speaker['photo']?.toString(), // ✅ Allow null for image
            };
          }).toList();
          _updateDisplayedSpeakers(); // ✅ Update paginated speakers
          isLoading = false;
        });

        await _cacheSpeakers(); // ✅ Cache speakers after fetching
      } else {
        throw Exception("Failed to load speakers.");
      }
    } catch (e) {
      print("❌ Error fetching speakers: $e");
      setState(() => isLoading = false);
    }
  }

  /// ✅ Update Displayed Speakers (Handles Pagination & Search)
  void _updateDisplayedSpeakers() {
    List<Map<String, dynamic>> filteredSpeakers = allSpeakers
        .where((speaker) =>
        speaker["name"].toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    int startIndex = currentPage * itemsPerPage;
    int endIndex = startIndex + itemsPerPage;

    setState(() {
      displayedSpeakers = filteredSpeakers.sublist(
          startIndex, endIndex > filteredSpeakers.length ? filteredSpeakers.length : endIndex);
    });
  }

  /// ✅ Go to Next Page
  void _nextPage() {
    if ((currentPage + 1) * itemsPerPage < allSpeakers.length) {
      setState(() {
        currentPage++;
        _updateDisplayedSpeakers();
      });
    }
  }

  /// ✅ Go to Previous Page
  void _previousPage() {
    if (currentPage > 0) {
      setState(() {
        currentPage--;
        _updateDisplayedSpeakers();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Speakers")),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: EdgeInsets.all(10),
            child: TextField(
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                    currentPage = 0; // ✅ Reset to first page on search
                    _updateDisplayedSpeakers();
                  });
                },
                decoration: InputDecoration(
                  labelText: "Search speakers...",
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: displayedSpeakers.length,
                itemBuilder: (context, index) {
                  var speaker = displayedSpeakers[index];
                  return Card(
                    margin: EdgeInsets.all(10),
                    child: ListTile(
                      leading: speaker["image"] != null
                          ? CircleAvatar(
                        backgroundImage: NetworkImage(speaker["image"]),
                      )
                          : null, // ✅ No placeholder if image is null
                      title: Text(
                        speaker["name"],
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(speaker["title"]),
                      trailing: Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SpeakerDetailScreen(
                              speakerId: speaker["id"], // ✅ Pass Speaker ID
                              name: speaker["name"],
                              title: speaker["title"],
                              organisation: speaker["organisation"],
                              image: speaker["image"],
                              bio: speaker["bio"],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            if (allSpeakers.length > itemsPerPage) // ✅ Only show pagination if needed
              Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: currentPage > 0 ? _previousPage : null,
                      child: Text("Previous"),
                    ),
                    Text("Page ${currentPage + 1}"),
                    ElevatedButton(
                      onPressed: (currentPage + 1) * itemsPerPage < allSpeakers.length
                          ? _nextPage
                          : null,
                      child: Text("Next"),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
  }
}
