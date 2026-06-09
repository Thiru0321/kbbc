import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_zxing/flutter_zxing.dart';
import 'package:wtlc/common/zxing_qr_code.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:wtlc/app/utils/safe_pop.dart';
import '../../theme/theme.dart';

/// Helper function to check if URL is valid for image loading
bool _isValidImageUrl(String? url) {
  return url != null &&
      url.isNotEmpty &&
      url != 'null' &&
      (url.startsWith('http://') || url.startsWith('https://'));
}

/// Redesigned ticket reward popup with banner image, QR code, and ticket count
class TicketRewardPopup extends StatelessWidget {
  const TicketRewardPopup({
    super.key,
    required this.title,
    required this.qrData,
    required this.imageUrl,
    required this.ticketCount,
    this.ticketLabel = "eTicket's",
  });

  final String title;
  final String qrData;
  final String imageUrl;
  final String ticketCount;
  final String ticketLabel;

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
              color: AppColors
                  .background, // Application background color from theme
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 60), // Space for half-out square image

                // Title
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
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

                // Instruction text
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Scan this QR code at the venue to claim your reward.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // QR Code
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ZxingQrImage(
                      data: qrData,
                      size: 180,
                      eccLevel: EccLevel.high,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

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

          // Image in gold-bordered frame (square, half in, half out at top) with logo fallback
          Positioned(
            top: -50, // Half out (image height is 100, so -50 puts it half out)
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 100, // Square image
                height: 100, // Square image
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.primary, // Gold border from theme
                    width: 2,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Logo as background fallback
                      Container(
                        color: AppColors.surfaceVariant,
                        padding: const EdgeInsets.all(12),
                        child: SvgPicture.asset(
                          AppColors.logoPath ??
                              AppColors.splashLogoPath ??
                              AppColors.defaultLogoPath,
                          fit: BoxFit.contain,
                          placeholderBuilder: (context) => Icon(
                            Icons.card_giftcard,
                            size: 32,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      // Network image on top if available
                      if (_isValidImageUrl(imageUrl))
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
          ),

          // Close button (top right corner of main dialog box)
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
