import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../config/api_config.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

class RegisterScreen extends StatefulWidget {
  final String category;
  final String? tokenCode;
  final double? price;

  RegisterScreen({required this.category, this.tokenCode, this.price});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  // Form Fields
  String firstName = "";
  String lastName = "";
  String gender = "Male";
  String title = "";
  String phone = "";
  String email = "";
  String organisation = "";
  String designation = "";
  String nationality = "";
  bool agreedToPolicies = false;
  bool _isProcessingPayment = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Register - ${widget.category}"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.tokenCode != null) _infoBox("Token Code: ${widget.tokenCode}"),
              if (widget.price != null) _infoBox("Price: ₦${widget.price!.toStringAsFixed(2)}"),
              SizedBox(height: 20),
              _buildTextField("First Name", (value) => firstName = value),
              _buildTextField("Last Name", (value) => lastName = value),
              _buildDropdownField("Gender", ["Male", "Female"], (value) => gender = value!),
              _buildTextField("Title", (value) => title = value),
              _buildTextField("Phone", (value) => phone = value, keyboardType: TextInputType.phone),
              _buildTextField("Email", (value) => email = value, keyboardType: TextInputType.emailAddress),
              _buildTextField("Organisation", (value) => organisation = value),
              _buildTextField("Designation", (value) => designation = value),
              _buildTextField("Nationality", (value) => nationality = value),
              SizedBox(height: 10),
              Row(
                children: [
                  Checkbox(
                    value: agreedToPolicies,
                    onChanged: (value) {
                      setState(() {
                        agreedToPolicies = value!;
                      });
                    },
                  ),
                  Expanded(
                    child: Text(
                      "I agree to the Privacy Policy and Cancellation Policy.",
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _customButton("Cancel", () => Navigator.pop(context), color: Colors.redAccent),
                  _customButton(
                    widget.tokenCode != null
                        ? "Submit"
                        : (_isProcessingPayment ? "Processing..." : "Proceed to Payment"),
                    _isProcessingPayment ? null : _submitForm,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // Save the form state to ensure all values are captured
      _formKey.currentState!.save();
      
      if (!agreedToPolicies) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("You must agree to the privacy policy."),
          backgroundColor: Colors.red,
        ));
        return;
      }
      
      print("📋 Form submitted with values:");
      print("  - Name: $firstName $lastName");
      print("  - Email: $email");
      print("  - Category: ${widget.category}");
      print("  - Price: ${widget.price}");
      
      if (widget.tokenCode != null) {
        _showSummary();
      } else {
        _processPayment();
      }
    }
  }

  Future<void> _processPayment() async {
    print("\n🎯 === PAYMENT PROCESS STARTED ===");
    print("📊 Widget price: ${widget.price}");
    print("📧 Email field: '$email'");
    
    if (widget.price == null || widget.price! <= 0) {
      print("⚠️ Invalid price. Skipping payment.");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Invalid price. Please try again."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (email.isEmpty) {
      print("⚠️ No email provided. Skipping payment.");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Email is required for payment."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isProcessingPayment = true);
    print("✅ Processing payment flag set to true");

    try {
      // Prepare payment data WITHOUT registering user first
      final paymentData = {
        'email': email,
        'full_name': '$firstName $lastName'.trim(),
        'tier': widget.category,
        'amount': (widget.price! * 100).toInt(), // Convert to kobo
      };

      print("\n🔄 Initializing payment FIRST (no registration yet):");
      print("   Data: $paymentData");
      print("   API Endpoint: /registration/initialize-payment-only");

      // Initialize Paystack payment WITHOUT creating user
      final response = await _apiService.post(
        '/registration/initialize-payment-only',
        paymentData,
      );

      print("\n🔍 Payment initialization response received:");
      print("   Full response: $response");
      print("   Success flag: ${response['success']}");

      if (response['success'] == true) {
        print("✅ Payment initialization successful!");
        
        final data = response['data'];
        print("   Response data: $data");
        
        final authorizationUrl = data['authorization_url'];
        final reference = data['reference'];

        print("\n🔗 Payment URL: $authorizationUrl");
        print("📝 Reference: $reference");

        if (authorizationUrl == null || authorizationUrl.isEmpty) {
          print("❌ ERROR: No payment URL received!");
          throw Exception('No payment URL received');
        }

        // Launch payment URL immediately
        print("\n🚀 Attempting to launch payment URL...");
        final uri = Uri.parse(authorizationUrl);
        print("   Parsed URI: $uri");
        
        print("   Checking if URL can be launched...");
        if (await canLaunchUrl(uri)) {
          print("   ✅ URL can be launched!");
          print("   Launching with mode: LaunchMode.externalApplication");
          
          final launched = await launchUrl(
            uri,
            mode: LaunchMode.externalApplication,
          );
          
          print("   Launch result: $launched");
          
          if (launched) {
            print("\n✅✅✅ Payment page opened successfully! ✅✅✅");
            
            // Show instructions and close this screen
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Complete payment in the browser. You'll be redirected after payment."),
                  backgroundColor: Colors.blue,
                  duration: Duration(seconds: 5),
                ),
              );
              
              print("   Navigating back from registration screen...");
              // Navigate back or to payment pending screen
              Navigator.pop(context);
            }
          } else {
            print("❌ ERROR: launchUrl returned false!");
            throw Exception('Failed to launch payment URL');
          }
        } else {
          print("❌ ERROR: Cannot launch URL!");
          throw Exception('Cannot launch URL: $authorizationUrl');
        }
      } else {
        print("❌ ERROR: Payment initialization failed!");
        print("   Message: ${response['message']}");
        throw Exception(response['message'] ?? "Payment initialization failed");
      }
    } catch (e) {
      print("\n🚨🚨🚨 PAYMENT ERROR: $e");
      print("   Error type: ${e.runtimeType}");
      print("   Stack trace: ${StackTrace.current}");
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error initializing payment: $e"),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessingPayment = false);
        print("✅ Processing payment flag set to false");
      }
      print("🎯 === PAYMENT PROCESS ENDED ===\n");
    }
  }

  void _showSummary() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SummaryScreen(
          firstName: firstName,
          lastName: lastName,
          gender: gender,
          title: title,
          phone: phone,
          email: email,
          organisation: organisation,
          designation: designation,
          nationality: nationality,
          tokenCode: widget.tokenCode,
          price: widget.price,
          onFinish: () {
            _showCompletionDialog();
          },
        ),
      ),
    );
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Registration Successful"),
        content: Text("Thank you for the successful completion of your registration. You will receive a confirmation mail with a QR code which you will present to collect your badge at the conference venue."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("OK")),
        ],
      ),
    );
  }

  Widget _infoBox(String text) {
    return Container(
      padding: EdgeInsets.all(12),
      margin: EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.green[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green[900]),
      ),
    );
  }

  Widget _buildTextField(String label, Function(String) onChanged, {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        onChanged: onChanged,
        onSaved: (value) => onChanged(value ?? ''),
        validator: (value) => value!.isEmpty ? "Required" : null,
      ),
    );
  }

  Widget _buildDropdownField(String label, List<String> options, Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        value: options[0],
        items: options.map((option) {
          return DropdownMenuItem(value: option, child: Text(option));
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _customButton(String text, VoidCallback? onPressed, {Color color = Colors.green}) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
      child: Text(text, style: TextStyle(color: Colors.white)),
    );
  }

  void _showSuccessDialog(String reference) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Payment Successful"),
        content: Text("Your payment was successful. Reference: $reference"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("OK")),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Payment Failed"),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("OK")),
        ],
      ),
    );
  }
}

class SummaryScreen extends StatelessWidget {
  final String firstName;
  final String lastName;
  final String gender;
  final String title;
  final String phone;
  final String email;
  final String organisation;
  final String designation;
  final String nationality;
  final String? tokenCode;
  final double? price;
  final VoidCallback onFinish;

  SummaryScreen({
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.title,
    required this.phone,
    required this.email,
    required this.organisation,
    required this.designation,
    required this.nationality,
    this.tokenCode,
    this.price,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Registration Summary"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (tokenCode != null) _infoBox("Token Code: $tokenCode"),
            if (price != null) _infoBox("Price: ₦${price!.toStringAsFixed(2)}"),
            SizedBox(height: 20),
            _buildSummaryItem("First Name", firstName),
            _buildSummaryItem("Last Name", lastName),
            _buildSummaryItem("Gender", gender),
            _buildSummaryItem("Title", title),
            _buildSummaryItem("Phone", phone),
            _buildSummaryItem("Email", email),
            _buildSummaryItem("Organisation", organisation),
            _buildSummaryItem("Designation", designation),
            _buildSummaryItem("Nationality", nationality),
            SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: onFinish,
                child: Text("Finish"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoBox(String text) {
    return Container(
      padding: EdgeInsets.all(12),
      margin: EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.green[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green[900]),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Text("$label: ", style: TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }
}