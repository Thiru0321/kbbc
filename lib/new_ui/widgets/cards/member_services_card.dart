import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../theme/theme.dart';

/// Data model for member information.
class MemberInfo {
  final String memberNumber;
  final String? memberName;
  final int points;
  final String? qrCodeData;
  final String? tierName;
  final String? tierColor;

  const MemberInfo({
    required this.memberNumber,
    this.memberName,
    this.points = 0,
    this.qrCodeData,
    this.tierName,
    this.tierColor,
  });
}

/// Member services card showing QR code and points.
///
/// Features:
/// - Member QR code display
/// - Points balance with icon
/// - Member number
/// - Tier badge (optional)
/// - Tap to show full QR code
class MemberServicesCard extends StatelessWidget {
  const MemberServicesCard({
    super.key,
    required this.memberInfo,
    this.onTap,
    this.onQrTap,
    this.compact = false,
  });

  /// Member information to display
  final MemberInfo memberInfo;

  /// Callback when card is tapped
  final VoidCallback? onTap;

  /// Callback when QR code area is tapped
  final VoidCallback? onQrTap;

  /// Whether to use compact layout
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _CompactLayout(
        memberInfo: memberInfo,
        onTap: onTap,
        onQrTap: onQrTap,
      );
    }

    return _FullLayout(
      memberInfo: memberInfo,
      onTap: onTap,
      onQrTap: onQrTap,
    );
  }
}

/// Full layout with horizontal QR and info.
class _FullLayout extends StatelessWidget {
  const _FullLayout({
    required this.memberInfo,
    this.onTap,
    this.onQrTap,
  });

  final MemberInfo memberInfo;
  final VoidCallback? onTap;
  final VoidCallback? onQrTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius:
              BorderRadius.circular(10), // Consistent 10px corner radius
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow.withValues(alpha: 0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // QR Code section
            GestureDetector(
              onTap: onQrTap,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.divider,
                    width: 1,
                  ),
                ),
                child: _QrCodeWidget(
                  data: memberInfo.qrCodeData ?? memberInfo.memberNumber,
                ),
              ),
            ),

            const SizedBox(width: 16),

            // Info section
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Member name
                  if (memberInfo.memberName != null) ...[
                    Text(
                      memberInfo.memberName!,
                      style: AppTypography.titleLarge.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                  ],

                  // Member number with tier
                  Row(
                    children: [
                      Text(
                        'Member #${memberInfo.memberNumber}',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (memberInfo.tierName != null) ...[
                        const SizedBox(width: 8),
                        _TierBadge(
                          tierName: memberInfo.tierName!,
                          tierColor: memberInfo.tierColor,
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Points display
                  _PointsDisplay(points: memberInfo.points),
                ],
              ),
            ),

            // Arrow icon
            SvgPicture.asset(
              AppAssets.iconCardArrow,
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(
                AppColors.textSecondary.withValues(alpha: 0.5),
                BlendMode.srcIn,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact layout for smaller spaces.
class _CompactLayout extends StatelessWidget {
  const _CompactLayout({
    required this.memberInfo,
    this.onTap,
    this.onQrTap,
  });

  final MemberInfo memberInfo;
  final VoidCallback? onTap;
  final VoidCallback? onQrTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius:
              BorderRadius.circular(10), // Consistent 10px corner radius
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // QR Code
            GestureDetector(
              onTap: onQrTap,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: _QrCodeWidget(
                  data: memberInfo.qrCodeData ?? memberInfo.memberNumber,
                  size: 40,
                ),
              ),
            ),

            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '#${memberInfo.memberNumber}',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  _PointsDisplay(points: memberInfo.points, compact: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// QR Code display widget.
class _QrCodeWidget extends StatelessWidget {
  const _QrCodeWidget({
    required this.data,
    this.size = 80,
  });

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    // For now, show a placeholder QR pattern
    // In production, use common/zxing_qr_code (flutter_zxing) to generate actual QR
    return Center(
      child: Icon(
        Icons.qr_code_2,
        size: size,
        color: AppColors.textPrimary,
      ),
    );
  }
}

/// Points display with icon.
class _PointsDisplay extends StatelessWidget {
  const _PointsDisplay({
    required this.points,
    this.compact = false,
  });

  final int points;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final formattedPoints = _formatPoints(points);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(compact ? 4 : 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.stars_rounded,
            size: compact ? 16 : 20,
            color: AppColors.primary,
          ),
        ),
        SizedBox(width: compact ? 6 : 8),
        Text(
          formattedPoints,
          style: compact
              ? AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                )
              : AppTypography.headlineMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
        ),
        SizedBox(width: compact ? 4 : 6),
        Text(
          'pts',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  String _formatPoints(int points) {
    if (points >= 1000000) {
      return '${(points / 1000000).toStringAsFixed(1)}M';
    } else if (points >= 1000) {
      return '${(points / 1000).toStringAsFixed(1)}K';
    }
    return points.toString();
  }
}

/// Tier badge widget.
class _TierBadge extends StatelessWidget {
  const _TierBadge({
    required this.tierName,
    this.tierColor,
  });

  final String tierName;
  final String? tierColor;

  @override
  Widget build(BuildContext context) {
    final color = tierColor != null
        ? Color(int.parse(tierColor!.replaceFirst('#', '0xFF')))
        : AppColors.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Text(
        tierName.toUpperCase(),
        style: AppTypography.labelSmall.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 10,
        ),
      ),
    );
  }
}
