import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/svg.dart';
import '../../theme/theme.dart';

/// Card text style for OfferCard
enum OfferCardTextStyle {
  /// Plain text without panel background (original style)
  simple,

  /// White panel background for text (default)
  panel,
}

/// Data model for offer items (different from reward cards)
class OfferCardData {
  final String title;
  final String description;
  final String imageUrl;
  final DateTime? expiryDate;
  final String? ticketCount;
  final String? ticketLabel;
  final VoidCallback? onTap;

  const OfferCardData({
    required this.title,
    required this.description,
    required this.imageUrl,
    this.expiryDate,
    this.ticketCount,
    this.ticketLabel,
    this.onTap,
  });
}

/// Offer card with configurable text style
/// Supports panel (default) and simple styles
/// Used in offers listing page
class OfferCard extends StatelessWidget {
  const OfferCard({
    super.key,
    required this.data,
    this.onTap,
    this.textStyle = OfferCardTextStyle.panel, // Panel style is default
    this.borderRadius = 12.0,
  });

  final OfferCardData data;
  final VoidCallback? onTap;
  final OfferCardTextStyle textStyle;
  final double borderRadius;

  /// Calculate days until expiry
  String? _getExpiryDays() {
    if (data.expiryDate == null) return null;

    final now = DateTime.now();
    final expiry = data.expiryDate!;
    final difference = expiry.difference(now);

    if (difference.isNegative) {
      return 'Expired';
    }

    final days = difference.inDays;
    if (days == 0) {
      return 'Expires today';
    } else if (days == 1) {
      return "Expires in 1 day";
    } else {
      return "Expires in $days days";
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? data.onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: textStyle == OfferCardTextStyle.panel
            ? _buildPanelStyle()
            : _buildSimpleStyle(),
      ),
    );
  }

  /// Panel style: Image on top with white panel below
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
          // Image with rounded corners at top only
          _buildImageSection(roundBottomCorners: false),

          // White panel below image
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

  /// Simple style: Image with text below (original style, no white panel)
  Widget _buildSimpleStyle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image card - all corners rounded
        _buildImageSection(roundBottomCorners: true),

        // Title and description below the card
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.title,
                style: AppTypography.cardTitle.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (data.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  data.description,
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
        ),
      ],
    );
  }

  /// White panel containing title and subtitle
  Widget _buildTextPanel() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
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
            data.title,
            style: AppTypography.cardTitle.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (data.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              data.description,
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

  /// Image section with expiry badge and ticket count badge
  Widget _buildImageSection({bool roundBottomCorners = true}) {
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
          ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: SizedBox(
              height: side,
              width: side,
              child:
                  _buildBackgroundImage(roundBottomCorners: roundBottomCorners),
            ),
          ),

          // Expiry banner at top left (black pill shape)
          if (_getExpiryDays() != null)
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.navBar,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getExpiryDays()!,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textOnDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

          // Ticket count badge at top right
          if (data.ticketCount != null &&
              data.ticketCount!.isNotEmpty &&
              int.tryParse(data.ticketCount!) != null &&
              int.tryParse(data.ticketCount!)! > 0)
            Positioned(
              top: 12,
              right: 12,
              child: _buildTicketBadge(),
            ),
        ],
      );
    });
  }

  /// Ticket count badge widget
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.navBar,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.confirmation_number_outlined,
            size: 16,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            displayLabel != null
                ? '${data.ticketCount} $displayLabel'
                : 'x${data.ticketCount}',
            style: AppTypography.labelSmall.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundImage({bool roundBottomCorners = true}) {
    final fallbackLogo = AppColors.logoPath ??
        AppColors.splashLogoPath ??
        AppColors.defaultLogoPath;

    // Logo-first strategy: show logo as background, hide when network image loads successfully
    return _ImageWithFallback(
      imageUrl: data.imageUrl,
      fallbackLogo: fallbackLogo,
      borderRadius: borderRadius,
      roundBottomCorners: roundBottomCorners,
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
        ));
  }
}
