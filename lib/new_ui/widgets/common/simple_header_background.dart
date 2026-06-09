import 'package:flutter/material.dart';
import '../../theme/theme.dart';

/// Simple rounded header background
/// A cleaner alternative to CustomHeaderShape without decorative patterns
class SimpleHeaderBackground extends StatelessWidget {
  const SimpleHeaderBackground({
    super.key,
    this.height = 120,
    this.borderRadius = 24,
    this.color,
    this.child,
  });

  final double height;
  final double borderRadius;
  final Color? color;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: color ?? AppColors.primary,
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
      child: child,
    );
  }
}
