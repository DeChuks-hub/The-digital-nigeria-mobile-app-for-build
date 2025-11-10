import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utils/token_manager.dart';

class SpeakerDetailScreen extends StatefulWidget {
  final String speakerId;
  final String name;
  final String title;
  final String organisation;
  final String? image; // ✅ Allow null image
  final String bio;

  SpeakerDetailScreen({
    required this.speakerId,
    required this.name,
    required this.title,
    required this.organisation,
    this.image, // ✅ Allow nullable image
    required this.bio,
  });

  @override
  _SpeakerDetailScreenState createState() => _SpeakerDetailScreenState();
}

class _SpeakerDetailScreenState extends State<SpeakerDetailScreen> {
  List<Map<String, dynamic>> sessions = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchSpeakerSessions();
  }

  /// ✅ Fetch Agenda Sessions for Speaker
  Future<void> fetchSpeakerSessions() async {
    try {
      String? token = await TokenManager.getToken();
      if (token == null) throw Exception("No authentication token found.");

      final response = await http.get(
        Uri.parse('https://btm.nigeriaenergysummit.com/api/v1/agendas?speaker_id=${widget.speakerId}'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("🔍 Speaker Sessions API Response Code: ${response.statusCode}");
      print("🔍 Speaker Sessions API Response Body: ${response.body}");

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body)['data'];
        setState(() {
          sessions = data.map<Map<String, dynamic>>((session) {
            return {
              "title": session['name'] ?? "Untitled Session",
              "date": session['date'] ?? "Unknown Date",
              "time": session['time'] ?? "Unknown Time",
            };
          }).toList();
          isLoading = false;
        });
      } else {
        throw Exception("Failed to load sessions.");
      }
    } catch (e) {
      print("❌ Error fetching speaker sessions: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Show image only if available
            if (widget.image != null && widget.image!.isNotEmpty)
              Center(
                child: CircleAvatar(
                  backgroundImage: NetworkImage(widget.image!),
                  radius: 60,
                ),
              ),
            SizedBox(height: 20),

            // ✅ Speaker Name
            Center(
              child: Text(
                widget.name,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 5),

            // ✅ Speaker Title & Organisation (Handles Null Values)
            Center(
              child: Text(
                widget.title.isNotEmpty ? widget.title : "Unknown Position",
                style: TextStyle(fontSize: 18, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ),
            Center(
              child: Text(
                widget.organisation.isNotEmpty ? widget.organisation : "Unknown Organisation",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 20),

            // ✅ Speaker Bio (Handles Null Values)
            Text(
              "Biography",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  widget.bio.isNotEmpty ? widget.bio : "No biography available.",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
            SizedBox(height: 20),

            // ✅ Speaker Sessions
            Text("Sessions", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),

            isLoading
                ? Center(child: CircularProgressIndicator())
                : sessions.isEmpty
                ? Text("No sessions available")
                : Expanded(
              child: ListView.builder(
                itemCount: sessions.length,
                itemBuilder: (context, index) {
                  var session = sessions[index];
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      title: Text(session["title"], style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("${session["date"]} - ${session["time"]}"),
                      leading: Icon(Icons.event, color: Colors.green),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
