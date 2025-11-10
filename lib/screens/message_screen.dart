import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utils/token_manager.dart';
import 'package:intl/intl.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MessageScreen extends StatefulWidget {
  @override
  _MessageScreenState createState() => _MessageScreenState();
}
/// ✅ Format Timestamp for UI Display
String _formatTimestamp(String timestamp) {
  try {
    DateTime parsedTime = DateTime.parse(timestamp).toLocal();
    return DateFormat('hh:mm a').format(parsedTime); // Example: "10:30 AM"
  } catch (e) {
    print("❌ Error parsing timestamp: $e");
    return "Invalid Time";
  }
}

class _MessageScreenState extends State<MessageScreen> with WidgetsBindingObserver {
  List<Map<String, dynamic>> messages = [];
  TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool isLoading = true;
  String? currentUserId;
  final PusherChannelsFlutter pusher = PusherChannelsFlutter();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    initializeApp();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    pusher.unsubscribe(channelName: "messages");
    pusher.disconnect();
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// ✅ Initialize App
  Future<void> initializeApp() async {
    await getCurrentUserId();
    await fetchMessages();
    setupPusher();
  }

  /// ✅ Get Current User ID
  Future<void> getCurrentUserId() async {
    String? userId = await TokenManager.getUserId();
    setState(() {
      currentUserId = userId;
    });
  }

  /// ✅ Fetch Messages from API
  Future<void> fetchMessages() async {
    if (currentUserId == null) await getCurrentUserId();
    if (currentUserId == null) return;

    try {
      String? token = await TokenManager.getToken();
      if (token == null) throw Exception("No authentication token found.");

      final response = await http.get(
        Uri.parse('https://btm.nigeriaenergysummit.com/api/v1/messages'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        List<Map<String, dynamic>> fetchedMessages = (body["messages"] as List)
            .map<Map<String, dynamic>>((message) => _formatMessage(message))
            .toList();

        setState(() {
          messages = fetchedMessages;
          isLoading = false;
        });

        scrollToBottom();
      }
    } catch (e) {
      print("❌ Error fetching messages: $e");
      setState(() => isLoading = false);
    }
  }

  void setupPusher() {
    try {
      print("🔄 Initializing Pusher...");
      pusher.init(
        apiKey: "817116d56fb2ff9df3d3",
        cluster: "ap2",
        onEvent: (event) {
          if (event.data.isEmpty || event.data == "{}") {
            print("⚠️ Warning: Empty event received, ignoring...");
            return;
          }

          print("📡 Pusher Event Received: ${event.data}");
          final Map<String, dynamic> data = json.decode(event.data);

          if (data["sender_id"] == null) {
            print("❌ Error: Pusher event received with null sender_id. Ignoring...");
            return;
          }

          // ✅ Ensure `sender_name` & `sender_role` exist before adding
          data["sender_name"] ??= "Unknown";  // ✅ Assign default value if null
          data["sender_role"] ??= "Guest";

          setState(() {
            messages.add(_formatMessage(data));
          });

          scrollToBottom();
        },
      );

      pusher.subscribe(channelName: "messages");
      pusher.connect();
      print("✅ Pusher Connected!");
    } catch (e) {
      print("❌ Pusher Error: $e");
    }
  }

  /// ✅ Format Messages for UI
  Map<String, dynamic> _formatMessage(Map<String, dynamic> message) {
    bool isMe = message['sender_id'].toString() == currentUserId;

    return {
      "id": message['id'] ?? DateTime.now().millisecondsSinceEpoch,
      "message": message['message'] ?? "[No Message]",
      "sender_id": message['sender_id'].toString(),
      "receiver_id": message['receiver_id'].toString(),
      "sender_name": isMe ? "You" : (message['sender_name'] ?? "Unknown"),
      "sender_role": message['sender_role'] ?? "Guest", // ✅ Fix sender role
      "receiver_name": message['receiver_name'] ?? "Unknown",
      "receiver_role": message['receiver_role'] ?? "Guest",
      "timestamp": _formatTimestamp(message['created_at']?.toString() ?? ""),
      "is_me": isMe,
    };
  }


  /// ✅ Send Message
  Future<void> sendMessage() async {
    if (_controller.text.trim().isEmpty || currentUserId == null) return;

    String messageText = _controller.text.trim();
    _controller.clear();

    try {
      String? token = await TokenManager.getToken();
      if (token == null) throw Exception("No authentication token found.");

      await http.post(
        Uri.parse('https://btm.nigeriaenergysummit.com/api/v1/messages'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          "receiver_id": "2",
          "message": messageText,
        }),
      );

      // ✅ No need to add message manually, we wait for Pusher
    } catch (e) {
      print("❌ Error sending message: $e");
    }
  }

  /// ✅ Format Timestamp
  String formatTimestamp(String timestamp) {
    try {
      DateTime parsedTime = DateTime.parse(timestamp).toLocal();
      return DateFormat('hh:mm a').format(parsedTime);
    } catch (e) {
      return "Invalid Time";
    }
  }

  /// ✅ Scroll to the latest message
  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// ✅ **BUILD METHOD (Fix for "Missing concrete implementation of 'State.build'")**
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Messages")),
      body: Column(
        children: [
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : ListView.builder(
              controller: _scrollController,
              itemCount: messages.length,
              itemBuilder: (context, index) {
                bool isMe = messages[index]["is_me"];

                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.blue[300] : Colors.green[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${messages[index]["sender_name"]} (${messages[index]["sender_role"]})",
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        Text(messages[index]["message"]),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: Text(
                            messages[index]["timestamp"],
                            style: TextStyle(fontSize: 12, color: Colors.white70),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

          ),
          Padding(
            padding: EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(child: TextField(controller: _controller)),
                IconButton(icon: Icon(Icons.send), onPressed: sendMessage),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
