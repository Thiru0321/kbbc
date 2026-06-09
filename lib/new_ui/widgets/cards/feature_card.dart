import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';

/// Feature card for the Features page
/// Shows a gradient background with large icon, title, and CTA
class FeatureCard extends StatelessWidget {
  final String title;
  final String cta;
  final IconData? icon;
  final String? emoji;
  final VoidCallback onTap;

  const FeatureCard({
    super.key,
    required this.title,
    required this.cta,
    this.icon,
    this.emoji,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.cardGradient,
          borderRadius: BorderRadius.circular(8),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            children: [
              // Content
              Padding(
                padding: EdgeInsets.all(10.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 13.sp, // Reduced from 16
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1A2744),
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      cta,
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 10.sp, // Reduced from 12
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF1A2744),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Large icon positioned at bottom-right with rotation
              Positioned(
                right: -5.w,
                bottom: -12.w,
                child: Transform.rotate(
                  angle: -0.262, // -15 degrees in radians
                  child: Opacity(
                    opacity: 0.85,
                    child: emoji != null
                        ? Text(
                            emoji!,
                            style: TextStyle(fontSize: 40.sp), // Reduced for shorter cards
                          )
                        : Icon(
                            icon ?? Icons.star_border,
                            size: 40.sp, // Reduced for shorter cards
                            color: Colors.black.withValues(alpha: 0.25),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
