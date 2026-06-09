import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../theme/theme.dart';

/// Card layout direction
enum CardLayout {
  /// Vertical layout - image on top, text below
  vertical,

  /// Horizontal layout - image on left, text on right
  horizontal,
}

/// Card text style
enum CardTextStyle {
  /// Plain text without panel background
  simple,

  /// White panel background for text (default)
  panel,
}

/// Data model for reward/offer items
class RewardCardData {
  final String title;
  final String description;
  final String imageUrl;
  final String? expiryDate;
  final String? ticketCount;
  final String? ticketLabel;
  final String? actionType;
  final String? status;
  final String? badgeText;
  final Color? badgeColor;
  final bool isPrintable;
  final String? smartCode;
  final String? location;
  final VoidCallback? onTap;

  const RewardCardData({
    required this.title,
    this.description = '',
    required this.imageUrl,
    this.expiryDate,
    this.ticketCount,
    this.ticketLabel,
    this.actionType,
    this.status,
    this.badgeText,
    this.badgeColor,
    this.isPrintable = false,
    this.smartCode,
    this.location,
    this.onTap,
  });
}

/// Reward card with configurable layout and text style
///
/// Layout options: vertical (image on top) or horizontal (image on left)
/// Text style options: panel (white background) or simple (no background)
///
/// Card title: 16px semi bold (AppTypography.cardTitle)
/// Card subtitle: 14px regular (AppTypography.cardSubtitle)
class RewardCard extends StatelessWidget {
  /// Create from data model
  const RewardCard({
    super.key,
    required this.data,
    this.onTap,
    this.layout = CardLayout.vertical,
    this.textStyle = CardTextStyle.panel, //₹ Panel style is default
    this.borderRadius = 12.0,
    this.horizontalImageWidth = 120.0,
  })  : title = null,
        imageUrl = null,
        description = null,
        ticketCount = null,
        ticketLabel = null,
        badgeText = null,
        badgeColor = null;

  /// Create with direct parameters (for convenience)
  const RewardCard.simple({
    super.key,
    required String this.title,
    required String this.imageUrl,
    this.description,
    this.ticketCount,
    this.ticketLabel,
    this.badgeText,
    this.badgeColor,
    this.onTap,
    this.layout = CardLayout.vertical,
    this.textStyle = CardTextStyle.panel,
    this.borderRadius = 12.0,
    this.horizontalImageWidth = 120.0,
  }) : data = null;

  final RewardCardData? data;
  final VoidCallback? onTap;
  final CardLayout layout;
  final CardTextStyle textStyle;
  final double borderRadius;
  final double horizontalImageWidth;

  // Direct parameters (used when data is null)
  final String? title;
  final String? imageUrl;
  final String? description;
  final int? ticketCount;
  final String? ticketLabel;
  final String? badgeText;
  final Color? badgeColor;

  // Getters to unify data access
  String get _title => data?.title ?? title ?? '';
  String get _imageUrl => data?.imageUrl ?? imageUrl ?? '';
  String get _description => data?.description ?? description ?? '';
  String? get _ticketCount => data?.ticketCount ?? ticketCount?.toString();
  String? get _ticketLabel => data?.ticketLabel ?? ticketLabel;
  String? get _badgeText => data?.badgeText ?? badgeText;
  Color? get _badgeColor => data?.badgeColor ?? badgeColor;
  String? get _expiryDate => data?.expiryDate;
  String? get _actionType => data?.actionType;
  String? get _status => data?.status;
  String? get _location => data?.location;
  bool get _isPrintable => data?.isPrintable ?? false;
  String? get _smartCode => data?.smartCode;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? data?.onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: layout == CardLayout.vertical
            ? _buildVerticalLayout()
            : _buildHorizontalLayout(),
      ),
    );
  }

  // ==================== VERTICAL LAYOUT ====================

  Widget _buildVerticalLayout() {
    if (textStyle == CardTextStyle.panel) {
      return _buildVerticalPanelStyle();
    }
    return _buildVerticalSimpleStyle();
  }

  /// Vertical Panel style: Image on top with white panel below
  Widget _buildVerticalPanelStyle() {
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
        // crossAxisAlignment: CrossAxisAlignment.start,
        // mainAxisSize: MainAxisSize.min,
        children: [
          // Image with rounded corners at top only
          _buildImageSection(roundBottomCorners: true),

          // White panel below image
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildVerticalTextPanel(),
          ),
        ],
      ),
    );
  }

  /// Vertical Simple style: Image with text below (no panel)
  Widget _buildVerticalSimpleStyle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image section - all corners rounded
        _buildImageSection(roundBottomCorners: true),

        const SizedBox(height: 6),

        // Text content (no background)
        _buildContentSection(),
      ],
    );
  }

  /// White panel for vertical layout
  Widget _buildVerticalTextPanel() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(borderRadius),
          bottomRight: Radius.circular(borderRadius),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Title
          Text(
            _title,
            style: AppTypography.cardTitle.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (_description.isNotEmpty || _location != null) ...[
            const SizedBox(height: 4),
            Text(
              _buildSubtitleText(),
              style: AppTypography.cardSubtitle.copyWith(
                fontSize: 14,
                height: 1.2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  // ==================== HORIZONTAL CAROUSEL LAYOUT ====================
  // Flexible height - image uses aspect ratio, panel is compact

  Widget _buildHorizontalLayout() {
    if (textStyle == CardTextStyle.panel) {
      return _buildHorizontalPanelStyle();
    }
    return _buildHorizontalSimpleStyle();
  }

  /// Horizontal Panel style: Image with aspect ratio, compact panel below
  Widget _buildHorizontalPanelStyle() {
    return Container(
      width: horizontalImageWidth,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Image with 2:1 aspect ratio
          ClipRRect(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(borderRadius),
              topRight: Radius.circular(borderRadius),
            ),
            child: AspectRatio(
              aspectRatio: 2.0, // 2:1 ratio
              child: _buildImage(),
            ),
          ),

          // Compact panel at bottom
          _buildHorizontalTextPanel(),
        ],
      ),
    );
  }

  /// Horizontal Simple style: Image on top, text below (no panel)
  Widget _buildHorizontalSimpleStyle() {
    return SizedBox(
      width: horizontalImageWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Image on top - all corners rounded
          ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: AspectRatio(
              aspectRatio: 2.0, // 2:1 ratio
              child: _buildImage(),
            ),
          ),

          const SizedBox(height: 6),

          // Plain text below
          Text(
            _title,
            style: AppTypography.cardTitle.copyWith(fontSize: 14),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (_description.isNotEmpty || _location != null) ...[
            const SizedBox(height: 2),
            Text(
              _buildSubtitleText(),
              style: AppTypography.cardSubtitle.copyWith(
                fontSize: 12,
                height: 1.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  /// Text panel for horizontal carousel - compact
  Widget _buildHorizontalTextPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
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
            _title,
            style: AppTypography.cardTitle.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (_description.isNotEmpty || _location != null) ...[
            const SizedBox(height: 2),
            Text(
              _buildSubtitleText(),
              style: AppTypography.cardSubtitle.copyWith(
                fontSize: 12,
                height: 1.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildImageSection({bool roundBottomCorners = true}) {
    final radius = roundBottomCorners
        ? BorderRadius.circular(borderRadius)
        : BorderRadius.only(
            topLeft: Radius.circular(borderRadius),
            topRight: Radius.circular(borderRadius),
          );

    // Fixed 200px height to match WhatsOnCard
    return LayoutBuilder(builder: (context, constraints) {
      final side = constraints.maxWidth;
      return Stack(
        children: [
          ClipRRect(
            borderRadius: radius,
            child: SizedBox(
              height: side,
              width: side,
              child: _buildImage(roundBottomCorners: roundBottomCorners),
            ),
          ),

          // Badge on image (expiry countdown or status)
          if (_badgeText != null ||
              _expiryDate != null ||
              (_status != null && _status!.isNotEmpty))
            Positioned(
              top: 12,
              left: 12,
              child: _buildBadge(),
            ),

          // Ticket count badge (if applicable)
          if (_ticketCount != null &&
              _ticketCount!.isNotEmpty &&
              _ticketCount != '1')
            Positioned(
              top: 12,
              right: 12,
              child: _buildTicketBadge(),
            ),
        ],
      );
    });
  }

  Widget _buildImage({bool roundBottomCorners = true}) {
    // Use the proper fallback widget that hides logo when image loads
    final fallbackLogo = AppColors.logoPath ??
        AppColors.splashLogoPath ??
        AppColors.defaultLogoPath;

    return _ImageWithFallback(
      imageUrl: _imageUrl,
      fallbackLogo: fallbackLogo,
      borderRadius: borderRadius,
      roundBottomCorners: roundBottomCorners,
    );
  }

  Widget _buildPlaceholderImage({bool roundBottomCorners = true}) {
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
          child: fallbackLogo.toLowerCase().endsWith('.svg')
              ? SvgPicture.asset(
                  fallbackLogo,
                  fit: BoxFit.contain,
                  placeholderBuilder: (_) => Icon(
                    Icons.card_giftcard,
                    size: 48,
                    color: AppColors.textTertiary,
                  ),
                )
              : Image.asset(
                  fallbackLogo,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.card_giftcard,
                    size: 48,
                    color: AppColors.textTertiary,
                  ),
                ),
        ));
  }

  Widget _buildBadge() {
    // Priority: custom badge text > expiry date > status
    String badgeLabel;
    if (_badgeText != null && _badgeText!.isNotEmpty) {
      badgeLabel = _badgeText!;
    } else if (_expiryDate != null && _expiryDate!.isNotEmpty) {
      badgeLabel = _expiryDate!;
    } else {
      badgeLabel = _status ?? '';
    }

    Color badgeColorValue;
    if (_badgeColor != null) {
      badgeColorValue = _badgeColor!;
    } else {
      // Default dark background for badge
      badgeColorValue = AppColors.textPrimary.withValues(alpha: 0.85);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: badgeColorValue,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        badgeLabel,
        style: AppTypography.labelMedium.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// When count is 1, display ticketLabel without trailing 'S (e.g. "TICKET'S" → "TICKET")
  Widget _buildTicketBadge() {
    final count = int.tryParse(_ticketCount ?? '') ?? 0;
    String? displayLabel = _ticketLabel;
    if (count == 1 &&
        displayLabel != null &&
        displayLabel.isNotEmpty &&
        displayLabel.endsWith("'S")) {
      displayLabel = displayLabel.substring(0, displayLabel.length - 2);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.textPrimary.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.confirmation_number_outlined,
            size: 14,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            displayLabel != null
                ? '$_ticketCount $displayLabel'
                : 'x$_ticketCount',
            style: AppTypography.labelSmall.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 4px padding above title
        const SizedBox(height: 4),

        // Title - 16px semi bold
        Text(
          _title,
          style: AppTypography.cardTitle.copyWith(
            fontSize: 16,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),

        // Description with bullet separators (description • date • location)
        // 14px normal, closer to title
        if (_description.isNotEmpty || _location != null) ...[
          const SizedBox(height: 2), // Reduced from 4 to move closer to title
          Text(
            _buildSubtitleText(),
            style: AppTypography.cardSubtitle.copyWith(
              fontSize: 14,
              height: 1.2, // Normal line height
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],

        // Action type badge (if needed)
        if (_actionType != null && _actionType!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _actionType!,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ],
    );
  }

  String _buildSubtitleText() {
    final List<String> parts = [];

    if (_description.isNotEmpty) {
      parts.add(_description);
    }

    if (_location != null && _location!.isNotEmpty) {
      parts.add(_location!);
    }

    return parts.join(' • ');
  }
}

/// Compact version of reward card (horizontal layout with card background)
class RewardCardCompact extends StatelessWidget {
  const RewardCardCompact({
    super.key,
    required this.data,
    this.onTap,
  });

  final RewardCardData data;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? data.onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        height: 100,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Image with 10px radius
            ClipRRect(
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(10)),
              child: SizedBox(
                width: 100,
                height: 100,
                child: _buildImage(),
              ),
            ),

            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Title - 18px semi bold
                    Text(
                      data.title,
                      style: AppTypography.cardTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (data.expiryDate != null &&
                        data.expiryDate!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        data.expiryDate!,
                        style: AppTypography.cardSubtitle.copyWith(
                          color: AppColors.textTertiary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Arrow
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(
                Icons.chevron_right,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    final fallbackLogo = AppColors.logoPath ??
        AppColors.splashLogoPath ??
        AppColors.defaultLogoPath;

    Widget buildFallbackContainer() {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.background,
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Center(
          child: Image.asset(
            fallbackLogo,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                Icons.card_giftcard,
                size: 32,
                color: AppColors.textTertiary,
              );
            },
          ),
        ),
      );
    }

    if (data.imageUrl.isEmpty) {
      return buildFallbackContainer();
    }

    return CachedNetworkImage(
      imageUrl: data.imageUrl,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(
        color: AppColors.background,
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ),
      ),
      errorWidget: (context, url, error) => buildFallbackContainer(),
    );
  }
}

/// Horizontal scrollable reward card - smaller width for horizontal lists
/// Shows one full card + partial of next to encourage scrolling
/// Supports panel (default) and simple text styles
class RewardCardHorizontal extends StatelessWidget {
  const RewardCardHorizontal({
    super.key,
    required this.data,
    this.onTap,
    this.cardWidth,
    this.textStyle = CardTextStyle.panel, // Panel style is default
    this.borderRadius = 12.0,
  });

  /// Create with direct parameters (for convenience)
  RewardCardHorizontal.simple({
    super.key,
    required String title,
    required String imageUrl,
    String? description,
    int? ticketCount,
    String? ticketLabel,
    String? badgeText,
    Color? badgeColor,
    this.onTap,
    this.cardWidth,
    this.textStyle = CardTextStyle.panel,
    this.borderRadius = 12.0,
  }) : data = RewardCardData(
          title: title,
          imageUrl: imageUrl,
          description: description ?? '',
          ticketCount: ticketCount?.toString(),
          ticketLabel: ticketLabel,
          badgeText: badgeText,
          badgeColor: badgeColor,
        );

  final RewardCardData data;
  final VoidCallback? onTap;
  final double? cardWidth;
  final CardTextStyle textStyle;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    // Calculate card width: show 1 card + ~70% of next card
    final screenWidth = MediaQuery.of(context).size.width;
    final effectiveCardWidth = cardWidth ?? (screenWidth - 32) * 0.58;

    return GestureDetector(
      onTap: onTap ?? data.onTap,
      child: Container(
        width: effectiveCardWidth,
        margin: EdgeInsets.only(right: 12.w),
        child: textStyle == CardTextStyle.panel
            ? _buildPanelStyle(effectiveCardWidth)
            : _buildSimpleStyle(effectiveCardWidth),
      ),
    );
  }

  /// Panel style: Image on top with white panel at bottom - flexible height
  Widget _buildPanelStyle(double width) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Image with 2:1 aspect ratio
          _buildImageSection(width, roundBottomCorners: false),

          // Panel at bottom - flexible
          _buildTextPanel(),
        ],
      ),
    );
  }

  /// Simple style: Image with text below (no panel)
  Widget _buildSimpleStyle(double width) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Image section - all corners rounded
        _buildImageSection(width, roundBottomCorners: true),

        SizedBox(height: 6.w),

        // Text content (no background)
        _buildContentSection(),
      ],
    );
  }

  /// Text panel for panel style - compact
  Widget _buildTextPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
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
            data.title,
            style: AppTypography.cardTitle.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (data.description.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              data.description,
              style: AppTypography.cardSubtitle.copyWith(
                fontSize: 12,
                height: 1.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildImageSection(double width, {bool roundBottomCorners = true}) {
    final borderWidth = 1.0;

    final outerRadius = roundBottomCorners
        ? BorderRadius.circular(borderRadius)
        : BorderRadius.only(
            topLeft: Radius.circular(borderRadius),
            topRight: Radius.circular(borderRadius),
          );

    final innerRadius = roundBottomCorners
        ? BorderRadius.circular(borderRadius - borderWidth)
        : BorderRadius.only(
            topLeft: Radius.circular(borderRadius - borderWidth),
            topRight: Radius.circular(borderRadius - borderWidth),
          );

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: outerRadius,
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.3),
              width: borderWidth,
            ),
          ),
          child: ClipRRect(
            borderRadius: innerRadius, // slightly smaller to sit inside border
            child: AspectRatio(
              aspectRatio: 1.0,
              child: _buildImage(roundBottomCorners: roundBottomCorners),
            ),
          ),
        ),

        // Badge on image
        if (data.badgeText != null ||
            data.expiryDate != null ||
            (data.status != null && data.status!.isNotEmpty))
          Positioned(
            top: 8,
            left: 8,
            child: _buildBadge(),
          ),

        // Ticket count badge
        if (data.ticketCount != null &&
            data.ticketCount!.isNotEmpty &&
            data.ticketCount != '0')
          Positioned(
            top: 8,
            right: 8,
            child: _buildTicketBadge(),
          ),
      ],
    );
  }

  Widget _buildImage({bool roundBottomCorners = true}) {
    final fallbackLogo = AppColors.logoPath ??
        AppColors.splashLogoPath ??
        AppColors.defaultLogoPath;

    final radius = roundBottomCorners
        ? BorderRadius.circular(borderRadius)
        : BorderRadius.only(
            topLeft: Radius.circular(borderRadius),
            topRight: Radius.circular(borderRadius),
          );

    Widget buildFallbackContainer() {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: radius, // Match parent border radius
          // border: Border.all(
          //   color: AppColors.primary.withValues(alpha: 0.3),
          //   width: 1,
          // ),
        ),
        padding: const EdgeInsets.all(12),
        child: Center(
          child: fallbackLogo.toLowerCase().endsWith('.svg')
          ? SvgPicture.asset(
              fallbackLogo,
              fit: BoxFit.contain,
              placeholderBuilder: (_) => Icon(
                Icons.card_giftcard,
                size: 36,
                color: AppColors.textTertiary,
              ),
            )
          : Image.asset(
              fallbackLogo,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Icon(
                Icons.card_giftcard,
                size: 36,
                color: AppColors.textTertiary,
              ),
            ),
        ),
      );
    }

    if (data.imageUrl.isEmpty) {
      return buildFallbackContainer();
    }

    return Container(
      color: AppColors.background, // Theme background color as base
      child: CachedNetworkImage(
        imageUrl: data.imageUrl,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          color: AppColors.background,
          child: Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
          ),
        ),
        errorWidget: (context, url, error) => buildFallbackContainer(),
      ),
    );
  }

  Widget _buildBadge() {
    String badgeLabel;
    if (data.badgeText != null && data.badgeText!.isNotEmpty) {
      badgeLabel = data.badgeText!;
    } else if (data.expiryDate != null && data.expiryDate!.isNotEmpty) {
      badgeLabel = data.expiryDate!;
    } else {
      badgeLabel = data.status ?? '';
    }

    Color badgeColorValue =
        data.badgeColor ?? AppColors.textPrimary.withValues(alpha: 0.85);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColorValue,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        badgeLabel,
        style: AppTypography.labelSmall.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 10,
        ),
      ),
    );
  }

  /// When count is 1, display ticketLabel without trailing 'S (e.g. "TICKET'S" → "TICKET")
  Widget _buildTicketBadge() {
    final count = int.tryParse(data.ticketCount ?? '') ?? 0;
    String? displayLabel = data.ticketLabel;
    if (count == 1 &&
        displayLabel != null &&
        displayLabel.isNotEmpty &&
        displayLabel.endsWith("'S")) {
      displayLabel = displayLabel.substring(0, displayLabel.length - 2);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.textPrimary.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.confirmation_number_outlined,
            size: 12,
            color: Colors.white,
          ),
          const SizedBox(width: 3),
          Text(
            displayLabel != null
                ? '${data.ticketCount} $displayLabel'
                : 'x${data.ticketCount}',
            style: AppTypography.labelSmall.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title - slightly smaller for horizontal cards
        Text(
          data.title,
          style: AppTypography.cardTitle.copyWith(
            fontSize: 14,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),

        // Description
        if (data.description.isNotEmpty) ...[
          SizedBox(height: 2.w),
          Text(
            data.description,
            style: AppTypography.cardSubtitle.copyWith(
              fontSize: 12,
              height: 1.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}

/// Image widget that shows fallback logo until network image successfully loads
/// Hides background logo once network image is confirmed loaded (even if transparent)
class _ImageWithFallback extends StatefulWidget {
  final String imageUrl;
  final String fallbackLogo;
  final double borderRadius;
  final bool roundBottomCorners;

  const _ImageWithFallback({
    required this.imageUrl,
    required this.fallbackLogo,
    this.borderRadius = 12.0,
    this.roundBottomCorners = true,
  });

  @override
  State<_ImageWithFallback> createState() => _ImageWithFallbackState();
}

class _ImageWithFallbackState extends State<_ImageWithFallback> {
  bool _imageLoaded = false;
  bool _imageError = false;

  @override
  Widget build(BuildContext context) {
    // If no image URL, just show fallback
    if (widget.imageUrl.isEmpty) {
      return _buildPlaceholderImage();
    }

    return Container(
      color: AppColors.background, // Theme background color as base
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Show fallback logo only if image hasn't loaded successfully or on error
          if (!_imageLoaded || _imageError) _buildPlaceholderImage(),

          // Network image
          CachedNetworkImage(
            imageUrl: widget.imageUrl,
            fit: BoxFit.cover,
            placeholder: (context, url) =>
                const SizedBox.shrink(), // Logo already visible
            errorWidget: (context, url, error) {
              // Mark error and keep showing logo
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    _imageError = true;
                    _imageLoaded = false;
                  });
                }
              });
              return const SizedBox.shrink(); // Keep logo visible
            },
            imageBuilder: (context, imageProvider) {
              // Image loaded successfully - hide background logo
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && !_imageLoaded) {
                  setState(() {
                    _imageLoaded = true;
                    _imageError = false;
                  });
                }
              });
              return Image(
                image: imageProvider,
                fit: BoxFit.cover,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    final radius = widget.roundBottomCorners
        ? BorderRadius.circular(widget.borderRadius)
        : BorderRadius.only(
            topLeft: Radius.circular(widget.borderRadius),
            topRight: Radius.circular(widget.borderRadius),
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
        child: widget.fallbackLogo.toLowerCase().endsWith('.svg')
            ? SvgPicture.asset(
                widget.fallbackLogo,
                fit: BoxFit.contain,
                placeholderBuilder: (_) => Icon(
                  Icons.card_giftcard,
                  size: 48,
                  color: AppColors.textTertiary,
                ),
              )
            : Image.asset(
                widget.fallbackLogo,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.card_giftcard,
                  size: 48,
                  color: AppColors.textTertiary,
                ),
              ),
      ),
    );
  }
}
