import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../screens/home_screen.dart';
import '../screens/agenda_screen.dart';
import '../screens/networking_screen.dart';
import '../screens/profile_screen.dart';

/// Fixed Bottom Navigation Bar with Screen Navigation
class FixedBottomNav extends StatelessWidget {
  final int currentIndex;

  const FixedBottomNav({
    Key? key,
    required this.currentIndex,
  }) : super(key: key);

  void _onItemTapped(BuildContext context, int index) {
    if (index == currentIndex) return; // Already on this screen

    Widget screen;
    switch (index) {
      case 0:
        screen = const HomeScreen();
        break;
      case 1:
        screen = const AgendaScreen();
        break;
      case 2:
        screen = const NetworkingScreen();
        break;
      case 3:
        screen = const ProfileScreen();
        break;
      default:
        return;
    }

    // Use pushReplacement to avoid stacking screens
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => screen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          // Determine slide direction based on index change
          final beginOffset = index > currentIndex 
              ? const Offset(1.0, 0.0)  // Slide from right
              : const Offset(-1.0, 0.0); // Slide from left
          
          const endOffset = Offset.zero;
          const curve = Curves.easeInOut;
          
          var tween = Tween(begin: beginOffset, end: endOffset)
              .chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);
          
          return SlideTransition(
            position: offsetAnimation,
            child: FadeTransition(
              opacity: animation,
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF00A651);
    const darkGrey = Color(0xFF666666);
    const pureWhite = Color(0xFFFFFFFF);

    return Container(
      decoration: BoxDecoration(
        color: pureWhite,
        boxShadow: [
          BoxShadow(
            color: primaryGreen.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(context, Icons.home, 'Home', 0, primaryGreen, darkGrey),
              _buildNavItem(context, Icons.calendar_today, 'Agenda', 1, primaryGreen, darkGrey),
              _buildNavItem(context, Icons.groups, 'Network', 2, primaryGreen, darkGrey),
              _buildNavItem(context, Icons.person, 'Profile', 3, primaryGreen, darkGrey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    IconData icon,
    String label,
    int index,
    Color primaryGreen,
    Color darkGrey,
  ) {
    final isSelected = currentIndex == index;

    return InkWell(
      onTap: () => _onItemTapped(context, index),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryGreen.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              duration: const Duration(milliseconds: 300),
              scale: isSelected ? 1.1 : 1.0,
              child: Icon(
                icon,
                color: isSelected ? primaryGreen : darkGrey,
                size: 24,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? primaryGreen : darkGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
