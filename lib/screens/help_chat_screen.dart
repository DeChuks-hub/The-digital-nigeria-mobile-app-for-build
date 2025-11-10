import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utils/token_manager.dart';
import 'dart:async';
import 'package:intl/intl.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import '../widgets/app_layout.dart';

class HelpChatScreen extends StatefulWidget {
  @override
  _HelpChatScreenState createState() => _HelpChatScreenState();
}

class _HelpChatScreenState extends State<HelpChatScreen> with WidgetsBindingObserver {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> messages = [];
  String? currentUserId;
  final PusherChannelsFlutter pusher = PusherChannelsFlutter();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    initializeChat();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    pusher.unsubscribe(channelName: "help-chat");
    pusher.disconnect();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// ✅ Handle App Lifecycle Changes
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setupPusher();
    }
  }

  /// ✅ Initialize Chat (User ID, Fetch Messages, Setup Pusher)
  Future<void> initializeChat() async {
    await getCurrentUserId();
    await fetchHelpDeskMessages();
    setupPusher();
  }

  /// ✅ Get Current User ID
  Future<void> getCurrentUserId() async {
    String? userId = await TokenManager.getUserId();
    setState(() {
      currentUserId = userId;
    });
  }

  /// ✅ Setup Pusher for Real-Time Updates
  bool _pusherConnected = false; // ✅ Prevent multiple connections

  void setupPusher() {
    if (_pusherConnected) return; // ✅ Avoid multiple connections
    _pusherConnected = true;

    try {
      pusher.init(
        apiKey: "817116d56fb2ff9df3d3",
        cluster: "ap2",
        onEvent: (event) {
          if (event.data.isEmpty || event.data == "{}") {
            print("⚠️ Empty event received, ignoring...");
            return;
          }

          print("📡 Pusher Event Received: ${event.data}");
          final Map<String, dynamic> data = json.decode(event.data);

          if (data.containsKey("id") && !messages.any((msg) => msg["id"] == data["id"])) {
            setState(() {
              messages.add(_formatMessage(data));
            });
            scrollToBottom();
          }
        },
      );

      pusher.subscribe(channelName: "help-chat");
      pusher.connect();
    } catch (e) {
      print("❌ Pusher Error: $e");
    }
  }

  /// ✅ Fetch Help Desk Messages
  Future<void> fetchHelpDeskMessages() async {
    if (currentUserId == null) await getCurrentUserId();

    try {
      String? token = await TokenManager.getToken();
      if (token == null) throw Exception("No authentication token found.");

      final response = await http.get(
        Uri.parse('https://btm.nigeriaenergysummit.com/api/v1/private-messages/2'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);

        // ✅ Ensure body["messages"] exists and is a list
        if (body == null || !body.containsKey("messages") || body["messages"] == null) {
          print("⚠️ No messages found, setting empty list.");
          setState(() {
            messages = [];
          });
          return;
        }

        List<Map<String, dynamic>> fetchedMessages = (body["messages"] as List<dynamic>)
            .map<Map<String, dynamic>>((message) => _formatMessage(message))
            .toList();

        setState(() {
          messages = fetchedMessages;
        });

        scrollToBottom();
      }
    } catch (e) {
      print("❌ Error fetching Help Desk messages: $e");
      setState(() => messages = []); // ✅ Ensure UI does not break
    }
  }

  /// ✅ Format Messages for UI
  Map<String, dynamic> _formatMessage(Map<String, dynamic> message) {
    bool isMe = message['sender_id'].toString() == currentUserId;

    return {
      "id": message['id'] ?? DateTime.now().millisecondsSinceEpoch,
      "sender_name": isMe ? "You" : (message['sender_name'] ?? "Unknown"),
      "sender_role": message['sender_role'] ?? "Guest",
      "receiver_name": message['receiver_name'] ?? "Unknown",
      "receiver_role": message['receiver_role'] ?? "Guest",
      "sender_id": message['sender_id'].toString(),
      "receiver_id": message['receiver_id'].toString(),
      "text": message['message'] ?? "[No Message]",
      "timestamp": _formatTimestamp(message['created_at']?.toString() ?? ""),
      "is_me": isMe,
    };
  }

  /// ✅ Send Message
  Future<void> sendMessage() async {
    if (_messageController.text.trim().isEmpty || currentUserId == null) return;

    String messageText = _messageController.text.trim();
    _messageController.clear();

    setState(() {
      messages.add({
        "id": DateTime.now().millisecondsSinceEpoch,
        "sender_name": "You",
        "sender_role": "Me",
        "sender_id": currentUserId,
        "receiver_id": "2", // Always sending to support
        "text": messageText,
        "timestamp": _formatTimestamp(DateTime.now().toString()),
        "is_me": true,
      });
    });

    scrollToBottom();

    try {
      String? token = await TokenManager.getToken();
      if (token == null) return;

      final response = await http.post(
        Uri.parse('https://btm.nigeriaenergysummit.com/api/v1/messages'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': "application/json",
        },
        body: json.encode({
          "receiver_id": "2",
          "message": messageText,
        }),
      );

      if (response.statusCode != 201) {
        print("❌ Error sending message: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ Error sending message: $e");
    }
  }

  /// ✅ Format Timestamp
  String _formatTimestamp(String timestamp) {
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

  /// ✅ UI for Help Chat
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Help Desk & Info Desk")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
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
                      child: Text(messages[index]["text"]),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(child: TextField(controller: _messageController)),
                  IconButton(icon: Icon(Icons.send), onPressed: sendMessage),
                ],
              ),
            ),
          ],
        ),
      );
  }
}
