import 'package:flutter/material.dart';
import '../widgets/app_layout.dart';
import 'home_screen.dart';

class WelcomeScreen extends StatelessWidget {
  final String userType; // Define userType parameter

  // Constructor to accept userType
  const WelcomeScreen({Key? key, required this.userType}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppLayout(initialIndex: 0); // Use the main layout with bottom navigation
  }
}
