import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:wtlc/new_ui/theme/app_colors.dart';

/// A network image widget that falls back to the theme logo when the image fails to load.
/// Use this anywhere you need to display dynamic images that might not be available.
class ThemedNetworkImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Widget? placeholder;
  final Widget? customErrorWidget;

  const ThemedNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.backgroundColor,
    this.placeholder,
    this.customErrorWidget,
  });

  @override
  Widget build(BuildContext context) {
    final fallbackLogo = AppColors.logoPath ?? AppColors.splashLogoPath ?? AppColors.defaultLogoPath;
    
    Widget imageWidget;
    
    if (imageUrl == null || imageUrl!.isEmpty) {
      // No URL provided, show fallback
      imageWidget = _buildFallbackImage(fallbackLogo);
    } else {
      imageWidget = CachedNetworkImage(
        imageUrl: imageUrl!,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, url) => placeholder ?? _buildPlaceholder(),
        errorWidget: (context, url, error) => 
            customErrorWidget ?? _buildFallbackImage(fallbackLogo),
      );
    }
    
    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }
    
    return imageWidget;
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: backgroundColor ?? AppColors.surfaceVariant,
      child: Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackImage(String logoPath) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.background,
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Image.asset(
          logoPath,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            // Ultimate fallback if even the logo asset fails
            return Icon(
              Icons.image_not_supported_outlined,
              size: 32,
              color: AppColors.textTertiary,
            );
          },
        ),
      ),
    );
  }
}

/// A simpler version for use in card thumbnails
class ThemedCardImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const ThemedCardImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return ThemedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: BoxFit.cover,
      borderRadius: borderRadius ?? BorderRadius.circular(12),
    );
  }
}
