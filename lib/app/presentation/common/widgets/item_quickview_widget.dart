import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:kbbc/new_ui/theme/theme.dart';

class ItemQuickView extends StatefulWidget {
  final String title;
  final String previewImagePath;
  final String actionDescription;
  final String itemType;
  final String sysId;
  final String transId;
  final String extUrl;

  const ItemQuickView({
    super.key,
    required this.title,
    required this.previewImagePath,
    required this.actionDescription,
    required this.itemType,
    required this.sysId,
    required this.transId,
    required this.extUrl,
  });

  @override
  State<ItemQuickView> createState() => _ItemQuickViewState();
}

class _ItemQuickViewState extends State<ItemQuickView> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Stack(
        fit: StackFit.expand, // Make stack fill parent
        clipBehavior: Clip.none, // Allow overflow for caption
        children: [
          // Image card - fills most of the space, leaving room for caption overlap
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: 25.w, // Space for overlapping caption box
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: AppColors.surfaceVariant, // Fallback background color
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: _buildImage(),
              ),
            ),
          ),

          // Floating caption box at bottom edge - overlapping outside
          Positioned(
            left: 24.w,
            right: 24.w,
            bottom: 0, // At the very bottom, overlapping outside
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.w),
              decoration: BoxDecoration(
                color: AppColors.bannerTextBox, // White background from theme
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: AppColors.primary, // Primary color border
                  width: 1,
                ),
              ),
              child: Text(
                widget.title,
                textScaler: const TextScaler.linear(1.0),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A2744), // Dark text for contrast
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Check if the image URL is valid
  bool _hasValidImageUrl() {
    final url = widget.previewImagePath;
    return url.isNotEmpty &&
        url != 'null' &&
        (url.startsWith('http://') || url.startsWith('https://'));
  }

  /// Build the theme logo fallback - always visible as background
  Widget _buildLogoFallback() {
    // Get the logo path with proper null/empty checking
    String logoAsset = AppColors.logoPath ??
        AppColors.splashLogoPath ??
        AppColors.defaultLogoPath;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Center(
        child: SvgPicture.asset(
          logoAsset,
          height: 80,
          fit: BoxFit.contain,
          placeholderBuilder: (context) => Icon(
            Icons.image_outlined,
            size: 60,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    // Strategy: Always show logo as background, then load network image on top
    // If network image fails, logo is already visible
    return Stack(
      fit: StackFit.expand,
      children: [
        // Bottom layer: Logo (always visible as fallback)
        _buildLogoFallback(),

        // Top layer: Network image (covers logo if loaded successfully)
        if (_hasValidImageUrl())
          Image.network(
            widget.previewImagePath,
            fit: BoxFit.fill,
            width: double.infinity,
            height: double.infinity,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) {
                // Image loaded successfully - show it
                return child;
              }
              // Still loading - show nothing (logo underneath is visible)
              return const SizedBox.shrink();
            },
            errorBuilder: (context, error, stackTrace) {
              // Return empty - logo underneath is already visible
              return const SizedBox.shrink();
            },
          ),
      ],
    );
  }
}
