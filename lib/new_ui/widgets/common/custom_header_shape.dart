import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../theme/theme.dart';

/// Custom header shape with rounded bottom corners
/// Replaces the PNG header image with a dynamic, theme-aware design
class CustomHeaderShape extends StatelessWidget {
  const CustomHeaderShape({
    super.key,
    this.height = 120,
    this.borderRadius = 24,
    this.showDecorativePattern = true,
  });

  final double height;
  final double borderRadius;
  final bool showDecorativePattern;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(borderRadius),
          bottomRight: Radius.circular(borderRadius),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: showDecorativePattern
          ? CustomPaint(
              painter: _HeaderPatternPainter(
                color: AppColors.primaryLight.withValues(alpha: 0.15),
              ),
            )
          : null,
    );
  }
}

/// Optional decorative pattern painter for the header
/// Creates subtle geometric patterns similar to the original header design
class _HeaderPatternPainter extends CustomPainter {
  _HeaderPatternPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Draw subtle star patterns
    for (var i = 0; i < 8; i++) {
      final x = (i * size.width / 8) + (size.width / 16);
      final y = (i % 2 == 0) ? size.height * 0.3 : size.height * 0.7;
      _drawStar(canvas, paint, Offset(x, y), 8);
    }

    // Draw checkmark patterns
    for (var i = 0; i < 6; i++) {
      final x = (i * size.width / 6) + (size.width / 12);
      final y = (i % 2 == 0) ? size.height * 0.5 : size.height * 0.8;
      _drawCheckmark(canvas, paint, Offset(x, y));
    }
  }

  void _drawStar(Canvas canvas, Paint paint, Offset center, double size) {
    const points = 5;
    final angle = (3.14159 * 2) / points;

    final path = Path();
    for (var i = 0; i < points; i++) {
      final x = center.dx +
          size * (i % 2 == 0 ? 1 : 0.5) * math.cos(math.pi * (angle * i));
      final y = center.dy +
          size * (i % 2 == 0 ? 1 : 0.5) * math.sin(math.pi * (angle * i));

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawCheckmark(Canvas canvas, Paint paint, Offset center) {
    final path = Path()
      ..moveTo(center.dx - 4, center.dy)
      ..lineTo(center.dx - 1, center.dy + 3)
      ..lineTo(center.dx + 4, center.dy - 3);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_HeaderPatternPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Clipper for creating custom header shapes
class HeaderClipper extends CustomClipper<Path> {
  HeaderClipper({this.borderRadius = 24});

  final double borderRadius;

  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(0, size.height - borderRadius)
      ..quadraticBezierTo(
        0,
        size.height,
        borderRadius,
        size.height,
      )
      ..lineTo(size.width - borderRadius, size.height)
      ..quadraticBezierTo(
        size.width,
        size.height,
        size.width,
        size.height - borderRadius,
      )
      ..lineTo(size.width, 0)
      ..close();

    return path;
  }

  @override
  bool shouldReclip(HeaderClipper oldClipper) =>
      oldClipper.borderRadius != borderRadius;
}
