import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../theme/theme.dart';

/// Data model for a member service item
class MemberServiceItem {
  final String title;
  final String? subtitle;
  final String actionText;
  final String? imageUrl;
  final String? iconPath; // Local asset path for icon
  final String? emoji; // Emoji to display (like feature cards)
  final VoidCallback? onTap;

  const MemberServiceItem({
    required this.title,
    this.subtitle,
    this.actionText = 'Explore Now →',
    this.imageUrl,
    this.iconPath,
    this.emoji,
    this.onTap,
  });
}

/// Member Services Panel widget
/// Displays services in a card-based layout with gradient backgrounds
///
/// Layout adapts based on number of items:
/// - 1 item: Full width card
/// - 2 items: 2 columns side by side
/// - 3 items: 1 large left + 2 small stacked right
/// - 4+ items: 2x2 grid
class MemberServicesPanel extends StatelessWidget {
  const MemberServicesPanel({
    super.key,
    required this.services,
    this.title,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final List<MemberServiceItem> services;
  final String? title;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    if (services.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Panel title
          if (title != null) ...[
            Text(
              title!,
              style: AppTypography.sectionTitle.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Services grid
          _buildServicesGrid(),
        ],
      ),
    );
  }

  Widget _buildServicesGrid() {
    switch (services.length) {
      case 1:
        return _ServiceCard(
          service: services[0],
          isLarge: true,
          index: 0,
        );
      case 2:
        return Row(
          children: [
            Expanded(
              child: _ServiceCard(service: services[0], index: 0),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ServiceCard(service: services[1], index: 1),
            ),
          ],
        );
      case 3:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Large card on left
            Expanded(
              child: _ServiceCard(
                service: services[0],
                isLarge: true,
                height: 220,
                index: 0,
              ),
            ),
            const SizedBox(width: 12),
            // Two stacked cards on right
            Expanded(
              child: Column(
                children: [
                  _ServiceCard(
                    service: services[1],
                    height: 104,
                    index: 1,
                  ),
                  const SizedBox(height: 12),
                  _ServiceCard(
                    service: services[2],
                    height: 104,
                    index: 2,
                  ),
                ],
              ),
            ),
          ],
        );
      default:
        // 4+ items: 2x2 grid
        return Column(
          children: [
            for (int i = 0; i < services.length; i += 2) ...[
              if (i > 0) const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ServiceCard(service: services[i], index: i),
                  ),
                  if (i + 1 < services.length) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child:
                          _ServiceCard(service: services[i + 1], index: i + 1),
                    ),
                  ] else
                    const Expanded(child: SizedBox()),
                ],
              ),
            ],
          ],
        );
    }
  }
}

/// Individual service card with gradient background
class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.service,
    this.isLarge = false,
    this.height,
    required this.index,
  });

  final MemberServiceItem service;
  final bool isLarge;
  final double? height;
  final int index;

  @override
  Widget build(BuildContext context) {
    // Get gradient from theme
    final gradient = _getServiceGradient();

    return GestureDetector(
      onTap: service.onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: height ?? (isLarge ? 180 : 120),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: gradient,
          ),
          child: Stack(
            clipBehavior: Clip
                .none, // Allow children to overflow, ClipRRect will clip them
            children: [
              // Text content
              Positioned(
                left: 0,
                top: 0,
                right: isLarge ? 80 : 60,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title - reduced from 18px to 16px to fit text on one line
                    Text(
                      service.title,
                      style: AppTypography.cardTitle.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16, // Reduced from 18px
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Subtitle
                    if (service.subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        service.subtitle!,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    // Removed action text (Explore Now, Order Now, etc.)
                  ],
                ),
              ),

              // Image/Icon
              Positioned(
                right: 0,
                bottom: 0,
                child: _buildImage(),
              ),

              // Arrow icon in top-right - positioned at edge (offset by padding)
              Positioned(
                right: -12,
                top: -12,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(10), // Match card corner
                      bottomLeft: Radius.circular(10),
                    ),
                  ),
                  child: Icon(
                    Icons.arrow_outward,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    final imageSize = isLarge ? 100.0 : 70.0;
    final emojiSize = isLarge ? 70.0 : 55.0; // Bigger emojis like feature cards

    // Prefer emoji (like feature cards style - positioned at bottom-right with rotation, clipped at edge)
    if (service.emoji != null && service.emoji!.isNotEmpty) {
      return Transform.translate(
        offset: Offset(15, 20), // Push outside to get clipped at edge
        child: Transform.rotate(
          angle: -0.262, // -15 degrees in radians (matching feature cards)
          child: Opacity(
            opacity: 0.85,
            child: Text(
              service.emoji!,
              style: TextStyle(fontSize: emojiSize),
            ),
          ),
        ),
      );
    }

    // Try network image
    if (service.imageUrl != null && service.imageUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: service.imageUrl!,
        width: imageSize,
        height: imageSize,
        fit: BoxFit.contain,
        placeholder: (_, __) => SizedBox(
          width: imageSize,
          height: imageSize,
        ),
        errorWidget: (_, __, ___) => _buildFallbackIcon(imageSize),
      );
    }

    // Try local icon/image
    if (service.iconPath != null && service.iconPath!.isNotEmpty) {
      if (service.iconPath!.endsWith('.svg')) {
        return SvgPicture.asset(
          service.iconPath!,
          width: imageSize,
          height: imageSize,
          fit: BoxFit.contain,
        );
      }
      return Image.asset(
        service.iconPath!,
        width: imageSize,
        height: imageSize,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _buildFallbackIcon(imageSize),
      );
    }

    return _buildFallbackIcon(imageSize);
  }

  Widget _buildFallbackIcon(double size) {
    final fallbackLogo = AppColors.logoPath ??
        AppColors.splashLogoPath ??
        AppColors.defaultLogoPath;
    return SizedBox(
      width: size,
      height: size,
      child: Padding(
        padding: EdgeInsets.all(size * 0.1),
        child: Image.asset(
          fallbackLogo,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              Icons.star_border,
              size: size * 0.6,
              color: AppColors.textTertiary.withValues(alpha: 0.5),
            );
          },
        ),
      ),
    );
  }

  LinearGradient _getServiceGradient() {
    // Use theme gradient colors
    final gradient = AppColors.cardGradient;

    // First three cards: top to bottom
    // Last card (4th): bottom-right to top-left
    if (index < 3) {
      // Top to bottom gradient for first 3 cards
      return LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: gradient.colors,
      );
    } else {
      // Bottom-right to top-left for 4th card and beyond
      return LinearGradient(
        begin: Alignment.bottomRight,
        end: Alignment.topLeft,
        colors: gradient.colors,
      );
    }
  }
}
