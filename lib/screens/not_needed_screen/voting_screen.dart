import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class VotingScreen extends StatefulWidget {
  @override
  _VotingScreenState createState() => _VotingScreenState();
}

class _VotingScreenState extends State<VotingScreen> {
  int _currentStep = 0;
  String? _selectedNominee;

  final List<Map<String, dynamic>> votingCategories = [
    {
      "category": "Best Oil and Gas Company of the Year",
      "nominees": ["Chevron", "Shell", "Total", "ExxonMobil"]
    },
    {
      "category": "Best IT Expert of the Year",
      "nominees": ["John Doe", "Jane Smith", "Michael Brown", "Alice Johnson"]
    },
    {
      "category": "Most Innovative Tech Startup",
      "nominees": ["Startup A", "Startup B", "Startup C"]
    },
    {
      "category": "Best Energy Solution Provider",
      "nominees": ["Company X", "Company Y", "Company Z"]
    },
    {
      "category": "Best Sustainable Initiative",
      "nominees": ["GreenTech", "EcoPower", "Sustaina"]
    }
  ];

  Future<void> _submitVote(String nominee, String category) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("auth_token");

    try {
      final response = await http.post(
        Uri.parse("https://btm.nigeriaenergysummit.com/api/vote"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "nominee": nominee,
          "category": category,
        }),
      );

      if (response.statusCode == 201) {
        setState(() {
          _selectedNominee = null;
          if (_currentStep < votingCategories.length - 1) {
            _currentStep++;
          } else {
            _showCompletionDialog();
          }
        });
      } else {
        throw Exception("Failed to submit vote");
      }
    } catch (error) {
      print("Error: $error");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error submitting vote. Please check your internet connection and try again.")),
      );
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Voting Complete"),
        content: Text("Thank you for voting! Your responses have been submitted."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = votingCategories[_currentStep];

    return Scaffold(
      appBar: AppBar(title: Text("Vote for Awards")),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${_currentStep + 1}. ${category["category"]}",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            ...category["nominees"].map<Widget>((nominee) => RadioListTile(
              title: Text(nominee),
              value: nominee,
              groupValue: _selectedNominee,
              onChanged: (value) {
                setState(() {
                  _selectedNominee = value as String?;
                });
              },
            )),
            SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: _selectedNominee == null
                    ? null
                    : () async {
                  await _submitVote(_selectedNominee!, category["category"]);
                  setState(() {}); // Ensure UI updates properly
                },
                child: Text("Submit & Next"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
