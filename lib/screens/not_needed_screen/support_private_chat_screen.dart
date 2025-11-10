import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utils/token_manager.dart';

class SupportPrivateChatScreen extends StatefulWidget {
  final String userId;
  final String userName;

  SupportPrivateChatScreen({required this.userId, required this.userName});

  @override
  _SupportPrivateChatScreenState createState() => _SupportPrivateChatScreenState();
}

class _SupportPrivateChatScreenState extends State<SupportPrivateChatScreen> {
  List<Map<String, dynamic>> messages = [];
  TextEditingController _controller = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMessages();
  }

  /// ✅ Fetch messages between Support and this user
  Future<void> fetchMessages() async {
    try {
      String? token = await TokenManager.getToken();
      if (token == null) throw Exception("No authentication token found.");

      final response = await http.get(
        Uri.parse('https://btm.nigeriaenergysummit.com/api/v1/support/chat/${widget.userId}'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        setState(() {
          messages = List<Map<String, dynamic>>.from(body['messages']);
          isLoading = false;
        });
      }
    } catch (e) {
      print("❌ Error fetching messages: $e");
      setState(() => isLoading = false);
    }
  }

  /// ✅ Send message
  Future<void> sendMessage() async {
    if (_controller.text.isEmpty) return;

    try {
      String? token = await TokenManager.getToken();
      if (token == null) throw Exception("No authentication token found.");

      final response = await http.post(
        Uri.parse('https://btm.nigeriaenergysummit.com/api/v1/messages'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({"receiver_id": widget.userId, "message": _controller.text}),
      );

      if (response.statusCode == 201) {
        fetchMessages(); // ✅ Refresh chat after sending
        _controller.clear();
      }
    } catch (e) {
      print("❌ Error sending message: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Chat with ${widget.userName}")),
      body: Column(
        children: [
          Expanded(
            child: isLoading ? Center(child: CircularProgressIndicator()) : ListView(
              children: messages.map((msg) => ListTile(title: Text(msg['message']))).toList(),
            ),
          ),
          TextField(controller: _controller, decoration: InputDecoration(hintText: "Type a message...")),
          ElevatedButton(onPressed: sendMessage, child: Text("Send")),
        ],
      ),
    );
  }
}
