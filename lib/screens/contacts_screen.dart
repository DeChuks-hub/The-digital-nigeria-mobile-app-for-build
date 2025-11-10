import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import '../utils/token_manager.dart';
import 'private_chat_screen.dart';

class ContactsScreen extends StatefulWidget {
  @override
  _ContactsScreenState createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  List<Map<String, dynamic>> contacts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchContacts();
  }

  /// ✅ Fetch Contacts from API
  Future<void> _fetchContacts() async {
    try {
      String? token = await TokenManager.getToken();
      if (token == null) throw Exception("No authentication token found.");

      final response = await http.get(
        Uri.parse('https://btm.nigeriaenergysummit.com/api/v1/my-contacts'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        setState(() {
          contacts = List<Map<String, dynamic>>.from(body['data'].map((contact) => {
            "id": contact["id"].toString(),
            "contact_profile_id": contact["contact_profile_id"].toString(),
            "firstname": contact["firstname"] ?? "Unknown",
            "lastname": contact["lastname"] ?? "Unknown",
            "email": contact["email"] ?? "No Email",
            "phone": contact["phone"] ?? "No Phone",
            "designation": contact["designation"] ?? "No Designation",
            "role": contact["role"] ?? "No Role",
            "organisation": contact["organisation"] ?? "No Organisation",
          }));
          isLoading = false;
        });
      } else {
        throw Exception("Failed to fetch contacts");
      }
    } catch (e) {
      print("❌ Error fetching contacts: $e");
      setState(() => isLoading = false);
    }
  }

  /// ✅ Delete Contact
  Future<void> _deleteContact(String contactId) async {
    try {
      String? token = await TokenManager.getToken();
      if (token == null) throw Exception("No authentication token found.");

      final response = await http.delete(
        Uri.parse('https://btm.nigeriaenergysummit.com/api/v1/my-contacts/$contactId'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        setState(() {
          contacts.removeWhere((contact) => contact["id"] == contactId);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("✅ Contact deleted successfully!")),
        );
      } else {
        throw Exception("Failed to delete contact. Response: ${response.body}");
      }
    } catch (e) {
      print("❌ Error deleting contact: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Failed to delete contact.")),
      );
    }
  }

  /// ✅ Open Private Chat with Contact
  void _openChat(Map<String, dynamic> contact) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PrivateChatScreen(
          receiverId: contact["contact_profile_id"],
          receiverName: "${contact["firstname"]} ${contact["lastname"]}",
        ),
      ),
    );
  }

  /// ✅ Export Contacts to CSV
  Future<void> _downloadCSV() async {
    List<List<dynamic>> csvData = [
      ["ID", "First Name", "Last Name", "Email", "Phone", "Designation", "Role", "Organisation"]
    ];

    contacts.forEach((contact) {
      csvData.add([
        contact["id"],
        contact["firstname"],
        contact["lastname"],
        contact["email"],
        contact["phone"],
        contact["designation"],
        contact["role"],
        contact["organisation"]
      ]);
    });

    String csv = const ListToCsvConverter().convert(csvData);

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/contacts.csv');

    await file.writeAsString(csv);

    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("✅ Contacts exported: ${file.path}")));
  }

  /// ✅ Scan QR Code using text input (fallback for web)
  Future<void> _scanQRCode() async {
    final TextEditingController qrController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Enter QR Code'),
        content: TextField(
          controller: qrController,
          decoration: InputDecoration(
            hintText: 'Enter QR code manually',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (qrController.text.isNotEmpty) {
                _processScannedData(qrController.text.trim());
              }
            },
            child: Text('Add Contact'),
          ),
        ],
      ),
    );
  }

  /// ✅ Process Scanned QR Data & Add Contact
  void _processScannedData(String qrCode) async {
    try {
      String? token = await TokenManager.getToken();
      if (token == null) throw Exception("Authentication required.");

      final response = await http.post(
        Uri.parse('https://btm.nigeriaenergysummit.com/api/v1/my-contacts'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({"qr_code": qrCode}),
      );

      if (response.statusCode == 201) {
        _fetchContacts();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("✅ Contact Added!")));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("❌ Error adding contact")));
    }
  }

  /// ✅ UI for Contacts List
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("My Contacts")),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : contacts.isEmpty
          ? Center(child: Text("No contacts found."))
          : ListView.builder(
        itemCount: contacts.length,
        itemBuilder: (context, index) {
          var contact = contacts[index];
          return Card(
            margin: EdgeInsets.symmetric(vertical: 6, horizontal: 10),
            child: ListTile(
              title: Text(
                "${contact["firstname"]} ${contact["lastname"]} (${contact["role"]})",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                "📧 ${contact["email"]}\n📞 ${contact["phone"]}\n🏢 ${contact["organisation"]}\n🧑‍💼 ${contact["designation"]}",
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.chat, color: Colors.green),
                    onPressed: () => _openChat(contact),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteContact(contact["id"]),
                  ),
                ],
              ),
            ),
          );
        },
      ),

      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(heroTag: "scanQR", child: Icon(Icons.qr_code_scanner), onPressed: _scanQRCode),
          SizedBox(height: 10),
          FloatingActionButton(heroTag: "downloadCSV", child: Icon(Icons.download), onPressed: _downloadCSV),
        ],
      ),
    );
  }
}
