import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/svg.dart';
import 'package:kbbc/app/utils/safe_pop.dart';
import '../../theme/theme.dart';

/// Helper function to check if URL is valid for image loading
bool _isValidImageUrl(String? url) {
  return url != null &&
      url.isNotEmpty &&
      url != 'null' &&
      (url.startsWith('http://') || url.startsWith('https://'));
}

/// Redesigned ticket reward popup without QR code - shows image at center instead
/// Used for tickets/eTickets that don't have QR code data
class TicketRewardPopupNoQr extends StatelessWidget {
  const TicketRewardPopupNoQr({
    super.key,
    required this.title,
    required this.imageUrl,
    required this.ticketCount,
    this.ticketLabel = "eTICKET'S",
    this.content,
    this.smartCode,
  });

  final String title;
  final String imageUrl;
  final String ticketCount;
  final String ticketLabel;
  final String? content;
  final String? smartCode;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Main dialog container
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),

                // Title
                Padding(
                  padding: const EdgeInsets.only(left: 24, right: 48, top: 4),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTypography.headlineMedium.copyWith(
                      fontVariations: const [FontVariation('wght', 700)],
                      fontSize: 20,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                const SizedBox(height: 8),

                // Content/Description (if provided)
                if (content != null && content!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      content!,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                if (content != null && content!.isNotEmpty)
                  const SizedBox(height: 16),

                // Image at center (instead of QR code) with logo fallback
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.textPrimary.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Logo as background fallback
                          Container(
                            color: AppColors.surfaceVariant,
                            padding: const EdgeInsets.all(24),
                            child: AppColors.logoPath!
                                    .toLowerCase()
                                    .endsWith('.svg')
                                ? SvgPicture.asset(
                                    AppColors.logoPath ??
                                        AppColors.splashLogoPath ??
                                        AppColors.defaultLogoPath,
                                    fit: BoxFit.contain,
                                    placeholderBuilder: (_) => Icon(
                                      Icons.card_giftcard,
                                      size: 48,
                                      color: AppColors.primary,
                                    ),
                                  )
                                : Image.asset(
                                    AppColors.logoPath ??
                                        AppColors.splashLogoPath ??
                                        AppColors.defaultLogoPath,
                                    fit: BoxFit.contain,
                                    errorBuilder:
                                        (context, error, stackTrace) => Icon(
                                      Icons.card_giftcard,
                                      size: 48,
                                      color: AppColors.primary,
                                    ),
                                  ),
                          ),
                          // Network image on top if available
                          if (imageUrl.isNotEmpty && _isValidImageUrl(imageUrl))
                            CachedNetworkImage(
                              imageUrl: imageUrl,
                              fit: BoxFit.cover,
                              placeholder: (context, url) =>
                                  const SizedBox.shrink(),
                              errorWidget: (context, url, error) =>
                                  const SizedBox.shrink(),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Ticket count indicator
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.textPrimary.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      'Available $ticketLabel - $ticketCount',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMedium.copyWith(
                        fontVariations: const [FontVariation('wght', 600)],
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Close button (top right corner)
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => safePop(context),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.textPrimary.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
