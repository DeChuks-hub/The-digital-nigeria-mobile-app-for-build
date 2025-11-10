import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:intl/intl.dart';
import '../utils/token_manager.dart';

class PrivateChatScreen extends StatefulWidget {
  final String receiverName;
  final String receiverId;

  PrivateChatScreen({required this.receiverName, required this.receiverId});

  @override
  _PrivateChatScreenState createState() => _PrivateChatScreenState();
}

class _PrivateChatScreenState extends State<PrivateChatScreen> {
  List<Map<String, dynamic>> privateMessages = [];
  TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? currentUserId;
  bool isLoading = true;
  Timer? _fetchTimer;

  @override
  void initState() {
    super.initState();
    initializeChat();
    startBackgroundFetching();
  }

  @override
  void dispose() {
    _fetchTimer?.cancel(); // Stop fetching when screen closes
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// ✅ Start Fetching Messages Periodically
  void startBackgroundFetching() {
    _fetchTimer = Timer.periodic(Duration(seconds: 5), (timer) {
      fetchPrivateMessages();
    });
  }

  /// ✅ Initialize Chat
  Future<void> initializeChat() async {
    await getCurrentUserId();
    if (currentUserId != null) {
      await fetchPrivateMessages();
    }
  }

  /// ✅ Get Current User ID
  Future<void> getCurrentUserId() async {
    String? userId = await TokenManager.getUserId();
    setState(() {
      currentUserId = userId;
    });
  }

  /// ✅ Fetch Private Messages
  Future<void> fetchPrivateMessages() async {
    try {
      String? token = await TokenManager.getToken();
      if (token == null) throw Exception("No authentication token found.");

      final response = await http.get(
        Uri.parse('https://btm.nigeriaenergysummit.com/api/v1/messages/private/${widget.receiverId}'),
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

        if (mounted) {
          setState(() {
            privateMessages = fetchedMessages;
            isLoading = false;
          });
        }
      } else {
        throw Exception("Failed to load messages");
      }
    } catch (e) {
      print("❌ Error fetching private messages: $e");
    }
  }

  /// ✅ Send Private Message & Scroll to Bottom
  Future<void> sendPrivateMessage() async {
    if (_controller.text.trim().isEmpty || currentUserId == null) return;

    String messageText = _controller.text.trim();
    _controller.clear();

    try {
      String? token = await TokenManager.getToken();
      if (token == null) throw Exception("No authentication token found.");

      await http.post(
        Uri.parse('https://btm.nigeriaenergysummit.com/api/v1/messages/private'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          "receiver_id": widget.receiverId,
          "message": messageText,
        }),
      );

      await fetchPrivateMessages(); // Fetch messages immediately after sending
      scrollToBottom(); // ✅ Scroll to bottom only when sending a message
    } catch (e) {
      print("❌ Error sending private message: $e");
    }
  }

  /// ✅ Scroll to the latest message (Only when sending a message)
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

  /// ✅ Format Messages for UI
  Map<String, dynamic> _formatMessage(Map<String, dynamic> message) {
    bool isMe = message['sender_id'].toString() == currentUserId;

    return {
      "id": message['id'] ?? DateTime.now().millisecondsSinceEpoch,
      "message": message['message'] ?? "[No Message]",
      "sender_id": message['sender_id'].toString(),
      "receiver_id": message['receiver_id'].toString(),
      "sender_name": isMe ? "You" : (message['sender_name'] ?? "Unknown"),
      "sender_role": message['sender_role'] ?? "Guest",
      "receiver_name": message['receiver_name'] ?? "Unknown",
      "receiver_role": message['receiver_role'] ?? "Guest",
      "timestamp": _formatTimestamp(message['created_at']?.toString() ?? ""),
      "is_me": isMe,
    };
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Chat with ${widget.receiverName}")),
      body: Column(
        children: [
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : ListView.builder(
              controller: _scrollController,
              itemCount: privateMessages.length,
              itemBuilder: (context, index) {
                bool isMe = privateMessages[index]["is_me"];
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Card(
                    color: isMe ? Colors.blue[300] : Colors.green[300],
                    margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${privateMessages[index]["sender_name"]} (${privateMessages[index]["sender_role"]})",
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          SizedBox(height: 5),
                          Text(
                            privateMessages[index]["message"],
                            style: TextStyle(color: Colors.white),
                          ),
                          Align(
                            alignment: Alignment.bottomRight,
                            child: Text(
                              privateMessages[index]["timestamp"],
                              style: TextStyle(fontSize: 12, color: Colors.white70),
                            ),
                          ),
                        ],
                      ),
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
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "Type a message...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.grey[200],
                    ),
                  ),
                ),
                SizedBox(width: 10),
                IconButton(
                  icon: Icon(Icons.send, color: Colors.blue),
                  onPressed: sendPrivateMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
