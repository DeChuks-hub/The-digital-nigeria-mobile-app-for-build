import 'package:flutter/material.dart';
import 'dart:math' as math;

/// 🔷 SHARP ROTATING BOUNCING DECAGON PAINTER
/// BACKED UP ON NOVEMBER 3, 2025
/// This was the original Neural Network Painter with the decagon animation
class NeuralNetworkPainter extends CustomPainter {
  final double animationValue;
  final double breathValue;
  final Color primaryColor;
  final Color accentColor;

  NeuralNetworkPainter({
    required this.animationValue,
    required this.breathValue,
    required this.primaryColor,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Calculate safe bounds to keep decagon inside hero section
    final maxRadius = math.min(size.width, size.height) * 0.28;
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    
    // Bouncing movement with smooth easing - keep within bounds
    final bounceX = math.sin(animationValue * math.pi * 2) * (size.width * 0.15);
    final bounceY = math.cos(animationValue * math.pi * 1.5) * (size.height * 0.12);
    
    // Current position (clamped to stay within bounds)
    final currentX = (centerX + bounceX).clamp(maxRadius + 20, size.width - maxRadius - 20);
    final currentY = (centerY + bounceY).clamp(maxRadius + 20, size.height - maxRadius - 20);
    
    // Rotation on axis
    final rotation = animationValue * math.pi * 4; // 2 full rotations per cycle
    
    // Draw the sharp decagon (10 sides)
    _drawSharpDecagon(
      canvas,
      Offset(currentX, currentY),
      maxRadius,
      rotation,
    );
  }

  void _drawSharpDecagon(Canvas canvas, Offset center, double radius, double rotation) {
    const sides = 10; // Decagon
    
    // 🎨 3D PERSPECTIVE TRANSFORMATION
    // Calculate 3D tilt based on rotation for depth effect
    final tiltX = math.sin(rotation) * 0.3; // X-axis tilt
    final tiltY = math.cos(rotation * 0.7) * 0.2; // Y-axis tilt
    
    // Create sharp decagon path with 3D perspective
    final path = Path();
    final List<Offset> vertices = [];
    
    for (int i = 0; i < sides; i++) {
      final angle = (2 * math.pi / sides) * i + rotation;
      
      // Apply 3D perspective transformation
      var x = math.cos(angle) * radius;
      var y = math.sin(angle) * radius;
      
      // 3D rotation on Y-axis (creates depth)
      final z = math.sin(angle + rotation) * radius * 0.4;
      final perspective = 1.0 / (1.0 + z / (radius * 3));
      
      x = x * perspective + (tiltX * radius * 0.2);
      y = y * perspective + (tiltY * radius * 0.15);
      
      final vertex = Offset(center.dx + x, center.dy + y);
      vertices.add(vertex);
      
      if (i == 0) {
        path.moveTo(vertex.dx, vertex.dy);
      } else {
        path.lineTo(vertex.dx, vertex.dy);
      }
    }
    path.close();
    
    // 🌑 BOTTOM SHADOW LAYER (3D depth shadow - positioned below)
    final shadowPath = Path();
    for (int i = 0; i < sides; i++) {
      final angle = (2 * math.pi / sides) * i + rotation;
      var x = math.cos(angle) * radius * 0.95;
      var y = math.sin(angle) * radius * 0.95;
      
      // Shadow offset for 3D effect
      final shadowOffset = Offset(8, 12);
      
      final vertex = Offset(
        center.dx + x + shadowOffset.dx,
        center.dy + y + shadowOffset.dy,
      );
      
      if (i == 0) {
        shadowPath.moveTo(vertex.dx, vertex.dy);
      } else {
        shadowPath.lineTo(vertex.dx, vertex.dy);
      }
    }
    shadowPath.close();
    
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20)
      ..style = PaintingStyle.fill;
    canvas.drawPath(shadowPath, shadowPaint);
    
    // Outer glow shadow for depth (multiple layers for 3D effect)
    for (int layer = 3; layer >= 1; layer--) {
      final glowPaint = Paint()
        ..color = primaryColor.withOpacity(0.15 * layer)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 15.0 * layer)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0 * layer;
      canvas.drawPath(path, glowPaint);
    }
    
    // 🎨 GRADIENT FILL WITH 3D LIGHTING
    // Calculate light position based on rotation
    final lightAngle = rotation * 2;
    final lightX = center.dx + math.cos(lightAngle) * radius * 0.5;
    final lightY = center.dy + math.sin(lightAngle) * radius * 0.5;
    
    final fillPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment(
          (lightX - center.dx) / radius,
          (lightY - center.dy) / radius,
        ),
        colors: [
          primaryColor.withOpacity(0.7 + breathValue * 0.2),
          primaryColor.withOpacity(0.45 + breathValue * 0.15),
          primaryColor.withOpacity(0.25),
          primaryColor.withOpacity(0.1),
        ],
        stops: const [0.0, 0.4, 0.7, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);
    
    // 🌟 3D BEVELED EDGES (highlight and shadow on each face)
    for (int i = 0; i < sides; i++) {
      final v1 = vertices[i];
      final v2 = vertices[(i + 1) % sides];
      
      // Calculate face normal for lighting
      final midPoint = Offset((v1.dx + v2.dx) / 2, (v1.dy + v2.dy) / 2);
      final toLight = Offset(lightX - midPoint.dx, lightY - midPoint.dy);
      final faceAngle = math.atan2(v2.dy - v1.dy, v2.dx - v1.dx);
      final lightFacing = math.cos(faceAngle - math.atan2(toLight.dy, toLight.dx));
      
      // Draw highlight or shadow based on light facing
      final edgePaint = Paint()
        ..color = lightFacing > 0
            ? Colors.white.withOpacity(0.4 * lightFacing)
            : Colors.black.withOpacity(0.2 * -lightFacing)
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke;
      
      canvas.drawLine(v1, v2, edgePaint);
    }
    
    // Sharp stroke outline - crisp and clean with 3D depth
    final strokePaint = Paint()
      ..color = primaryColor.withOpacity(0.95)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;
    canvas.drawPath(path, strokePaint);
    
    // Inner highlight ring for 3D depth
    final innerStrokePaint = Paint()
      ..color = Colors.white.withOpacity(0.5 + breathValue * 0.3)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    
    final innerPath = Path();
    final innerRadius = radius * 0.7;
    for (int i = 0; i < sides; i++) {
      final angle = (2 * math.pi / sides) * i + rotation;
      
      var x = math.cos(angle) * innerRadius;
      var y = math.sin(angle) * innerRadius;
      
      // Apply same 3D transformation
      final z = math.sin(angle + rotation) * innerRadius * 0.4;
      final perspective = 1.0 / (1.0 + z / (innerRadius * 3));
      
      x = x * perspective + (tiltX * innerRadius * 0.2);
      y = y * perspective + (tiltY * innerRadius * 0.15);
      
      if (i == 0) {
        innerPath.moveTo(center.dx + x, center.dy + y);
      } else {
        innerPath.lineTo(center.dx + x, center.dy + y);
      }
    }
    innerPath.close();
    canvas.drawPath(innerPath, innerStrokePaint);
    
    // Central glowing core with 3D sphere effect
    final coreRadius = radius * 0.15;
    final corePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withOpacity(0.9),
          primaryColor.withOpacity(0.7),
          primaryColor.withOpacity(0.4),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: coreRadius))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, coreRadius, corePaint);
    
    // Bright center highlight (3D specular reflection)
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..style = PaintingStyle.fill;
    final highlightOffset = Offset(
      center.dx - coreRadius * 0.3,
      center.dy - coreRadius * 0.3,
    );
    canvas.drawCircle(highlightOffset, coreRadius * 0.4, highlightPaint);
    
    // Draw connecting lines from center to vertices with 3D depth
    for (int i = 0; i < sides; i++) {
      final v = vertices[i];
      
      // Calculate distance for depth effect
      final distance = (v - center).distance / radius;
      
      final linesPaint = Paint()
        ..color = primaryColor.withOpacity((0.3 + breathValue * 0.15) * distance)
        ..strokeWidth = 1.5 * distance
        ..style = PaintingStyle.stroke;
      
      canvas.drawLine(center, v, linesPaint);
    }
  }

  @override
  bool shouldRepaint(NeuralNetworkPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.breathValue != breathValue;
  }
}
