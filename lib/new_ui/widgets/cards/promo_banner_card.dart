import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../theme/theme.dart';

/// Promotional banner card with image and text caption below.
/// 
/// Design:
/// - Top: Image with decorative gold border frame
/// - Bottom: Cream/off-white text box with title
/// - Rounded corners throughout
/// - Subtle shadow for depth
class PromoBannerCard extends StatelessWidget {
  const PromoBannerCard({
    super.key,
    this.imageUrl,
    this.assetPath,
    required this.title,
    this.subtitle,
    this.onTap,
    this.width,
    this.imageHeight = 180,
    this.borderWidth = 3,
    this.borderRadius = 5, // Consistent 5px corner radius
  });

  /// Network image URL
  final String? imageUrl;

  /// Local asset path (takes precedence over imageUrl)
  final String? assetPath;

  /// Title text displayed below the image
  final String title;

  /// Optional subtitle text
  final String? subtitle;

  /// Callback when card is tapped
  final VoidCallback? onTap;

  /// Card width (defaults to full width)
  final double? width;

  /// Height of the image section
  final double imageHeight;

  /// Width of the decorative border
  final double borderWidth;

  /// Border radius for corners
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Image with decorative border
            _ImageSection(
              imageUrl: imageUrl,
              assetPath: assetPath,
              height: imageHeight,
              borderWidth: borderWidth,
              borderRadius: borderRadius,
            ),
            
            // Text caption box
            _CaptionBox(
              title: title,
              subtitle: subtitle,
              borderRadius: borderRadius,
            ),
          ],
        ),
      ),
    );
  }
}

/// Image section with decorative gold border frame.
class _ImageSection extends StatelessWidget {
  const _ImageSection({
    this.imageUrl,
    this.assetPath,
    required this.height,
    required this.borderWidth,
    required this.borderRadius,
  });

  final String? imageUrl;
  final String? assetPath;
  final double height;
  final double borderWidth;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(borderRadius),
          topRight: Radius.circular(borderRadius),
        ),
        // Gold/amber decorative border
        border: Border.all(
          color: AppColors.primary,
          width: borderWidth,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(borderRadius - borderWidth),
          topRight: Radius.circular(borderRadius - borderWidth),
        ),
        child: _buildImage(),
      ),
    );
  }

  Widget _buildImage() {
    if (assetPath != null) {
      return Image.asset(
        assetPath!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _buildPlaceholder(),
      );
    }

    if (imageUrl != null) {
      return CachedNetworkImage(
        imageUrl: imageUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        placeholder: (_, __) => _buildLoadingPlaceholder(),
        errorWidget: (_, __, ___) => _buildPlaceholder(),
      );
    }

    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    final fallbackLogo = AppColors.logoPath ?? AppColors.splashLogoPath ?? AppColors.defaultLogoPath;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Image.asset(
          fallbackLogo,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              Icons.image_outlined,
              size: 48,
              color: AppColors.textSecondary.withValues(alpha: 0.5),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoadingPlaceholder() {
    return Container(
      color: AppColors.surfaceVariant,
      child: Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

/// Caption box below the image.
class _CaptionBox extends StatelessWidget {
  const _CaptionBox({
    required this.title,
    this.subtitle,
    required this.borderRadius,
  });

  final String title;
  final String? subtitle;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        // White background from theme
        color: AppColors.bannerTextBox,
        // Primary color border/outline
        border: Border.all(
          color: AppColors.primary,
          width: 1,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(borderRadius),
          bottomRight: Radius.circular(borderRadius),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Title
          Text(
            title,
            style: AppTypography.titleMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          
          // Subtitle (if provided)
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
