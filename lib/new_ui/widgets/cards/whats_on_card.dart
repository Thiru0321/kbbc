import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../theme/theme.dart';

/// Card display style for WhatsOnCard
enum WhatsOnCardStyle {
  /// Image with text directly below (simple style)
  simple,

  /// Image with white rounded panel overlay containing text (default)
  panel,
}

/// Data model for a What's On item.
class WhatsOnItem {
  final String title;
  final String description;
  final String imageUrl;
  final String? startDate;
  final String? endDate;
  final String? location;
  final String? transactionId;
  final String? itemType;
  final String? venueSystemId;
  final String? extUrl;
  final String? actionDescription;
  final String? compTags;

  const WhatsOnItem({
    required this.title,
    required this.description,
    required this.imageUrl,
    this.startDate,
    this.endDate,
    this.location,
    this.transactionId,
    this.itemType,
    this.venueSystemId,
    this.extUrl,
    this.actionDescription,
    this.compTags,
  });

  /// Calculate days until expiration
  int? get daysUntilExpiry {
    if (endDate == null || endDate!.isEmpty) return null;
    try {
      final end = DateTime.parse(endDate!);
      final now = DateTime.now();
      final diff = end.difference(now).inDays;
      return diff >= 0 ? diff : null;
    } catch (_) {
      return null;
    }
  }

  /// Format the start date for display (e.g., "14 OCT 2025")
  String? get formattedStartDate {
    if (startDate == null || startDate!.isEmpty) return null;
    try {
      final date = DateTime.parse(startDate!);
      return '${date.day} ${_monthAbbr(date.month)} ${date.year}';
    } catch (_) {
      return startDate;
    }
  }

  /// Format the short date for subtitle (e.g., "14-Oct-25")
  String? get shortStartDate {
    if (startDate == null || startDate!.isEmpty) return null;
    try {
      final date = DateTime.parse(startDate!);
      return '${date.day}-${_monthAbbr(date.month)}-${date.year.toString().substring(2)}';
    } catch (_) {
      return startDate;
    }
  }

  static String _monthAbbr(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }
}

/// Card widget for What's On items.
///
/// Features:
/// - Two display styles: simple (text below) or panel (white overlay panel)
/// - Full-width image with rounded corners
/// - Badge in top-left (expiry countdown or date)
/// - Title and description/subtitle
class WhatsOnCard extends StatelessWidget {
  const WhatsOnCard({
    super.key,
    required this.item,
    this.onTap,
    this.imageHeight = 200,
    this.borderRadius = 12.0,
    this.cardStyle = WhatsOnCardStyle.panel, // Panel style is default
    this.panelHeight = 80.0, // Fixed panel height
  });

  final WhatsOnItem item;
  final VoidCallback? onTap;
  final double imageHeight;
  final double borderRadius;
  final WhatsOnCardStyle cardStyle;
  final double panelHeight; // Height of the white panel overlay

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: GestureDetector(
        onTap: onTap,
        child: cardStyle == WhatsOnCardStyle.panel
            ? _buildPanelStyle()
            : _buildSimpleStyle(),
      ),
    );
  }

  /// Panel style: Image on top with white panel below (no overlap)
  Widget _buildPanelStyle() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Image takes full space
          _buildImageWithBadge(roundBottomCorners: true),

          // Text panel docked at bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildTextPanel(),
          ),
        ],
      ),
    );
  }

  /// Simple style: Image with text below
  Widget _buildSimpleStyle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image with badge
        _buildImageWithBadge(),

        const SizedBox(height: 10),

        // Title - 16px semi bold
        Text(
          item.title,
          style: AppTypography.cardTitle.copyWith(
            fontSize: 16,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),

        const SizedBox(height: 4),

        // Subtitle
        _buildSubtitle(),
      ],
    );
  }

  /// White panel containing title and subtitle (below image, not overlapping)
  Widget _buildTextPanel() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,

        // 🔥 TOP BORDER ONLY
        border: Border(
          top: BorderSide(
            color: AppColors.cardBorder,
            width: 1,
          ),
        ),

        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(borderRadius),
          bottomRight: Radius.circular(borderRadius),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            item.title,
            style: AppTypography.cardTitle.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (_hasSubtitle) ...[
            const SizedBox(height: 4),
            _buildSubtitle(),
          ],
        ],
      ),
    );
  }

  /// Check if there's any subtitle content
  bool get _hasSubtitle {
    return item.description.isNotEmpty ||
        item.shortStartDate != null ||
        (item.location != null && item.location!.isNotEmpty);
  }

  Widget _buildImageWithBadge({bool roundBottomCorners = true}) {
    final radius = roundBottomCorners
        ? BorderRadius.circular(borderRadius)
        : BorderRadius.only(
            topLeft: Radius.circular(borderRadius),
            topRight: Radius.circular(borderRadius),
          );

    return LayoutBuilder(builder: (context, constraints) {
      final side = constraints.maxWidth;
      return Stack(
        children: [
          // Image with logo-first strategy
          ClipRRect(
            borderRadius: radius,
            child: Container(
              height: side,
              width: side,
              color: AppColors.background, // Theme background color as base
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Logo as background (always visible first)
                  _buildFallbackImage(roundBottomCorners: roundBottomCorners),
                  // Network image loads on top
                  if (item.imageUrl.isNotEmpty)
                    Container(
                      color: AppColors
                          .background, // Theme background color for loaded images
                      child: CachedNetworkImage(
                          imageUrl: item.imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, __) =>
                              _buildFallbackImage(), // Logo already visible
                          errorWidget: (_, __, ___) => _buildFallbackImage()
                          // Keep logo visible on error
                          ),
                    ),
                ],
              ),
            ),
          ),

          // Badge
          Positioned(
            top: 12,
            left: 12,
            child: _buildBadge(),
          ),
        ],
      );
    });
  }

  Widget _buildFallbackImage({bool roundBottomCorners = true}) {
    final fallbackLogo = AppColors.logoPath ??
        AppColors.splashLogoPath ??
        AppColors.defaultLogoPath;

    final radius = roundBottomCorners
        ? BorderRadius.circular(borderRadius)
        : BorderRadius.only(
            topLeft: Radius.circular(borderRadius),
            topRight: Radius.circular(borderRadius),
          );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: radius, // Match parent border radius
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Center(
        child: SvgPicture.asset(
          fallbackLogo,
          fit: BoxFit.contain,
          placeholderBuilder: (context) => Icon(
            Icons.image_outlined,
            size: 48,
            color: AppColors.textTertiary,
          ),
        ),
      ),
    );
  }

  Widget _buildBadge() {
    final daysLeft = item.daysUntilExpiry;

    String badgeText;

    // Always show "Expire in X day's" format (like My Offers)
    if (daysLeft != null) {
      badgeText = daysLeft == 0
          ? 'Expires Today'
          : daysLeft == 1
              ? 'Expires in 1 day'
              : 'Expires in $daysLeft days';
    } else {
      // Fallback to start date if no end date available
      badgeText = item.formattedStartDate ?? 'PROMOTION';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.navBar, // Dark/black background
        borderRadius: BorderRadius.circular(20), // More rounded like My Offers
      ),
      child: Text(
        badgeText,
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.textOnDark,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    final List<String> parts = [];

    // Add description (truncated if needed)
    if (item.description.isNotEmpty) {
      final desc = item.description.length > 40
          ? '${item.description.substring(0, 40)}...'
          : item.description;
      parts.add(desc);
    }

    // Add date
    // if (item.shortStartDate != null) {
    //   parts.add(item.shortStartDate!);
    // }

    // // Add location if available
    // if (item.location != null && item.location!.isNotEmpty) {
    //   parts.add(item.location!);
    // }

    if (parts.isEmpty) {
      return const SizedBox.shrink();
    }

    // 14px normal with normal line height (matching RewardCard)
    return Text(
      parts.join(' • '),
      style: AppTypography.cardSubtitle.copyWith(
        fontSize: 14,
        height: 1.2,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
