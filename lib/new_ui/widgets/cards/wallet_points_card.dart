import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rxp2_common/rxcommon.dart';

import '../../../app/constant/constant.dart';
import '../../../common/rxp2appspecific.dart';
import '../../theme/theme.dart';

/// Data model for wallet points display
class WalletPointsData {
  final int currentPoints;
  final int pointsToNextTier;
  final int maxPoints;
  final String tierLevel;
  final String? tierColor;
  final String? logoPath;

  const WalletPointsData({
    required this.currentPoints,
    required this.pointsToNextTier,
    required this.maxPoints,
    required this.tierLevel,
    this.tierColor,
    this.logoPath,
  });

  const WalletPointsData.empty()
      : currentPoints = 0,
        pointsToNextTier = 0,
        maxPoints = 10000,
        tierLevel = '',
        tierColor = null,
        logoPath = null;

  /// Calculate progress (0.0 to 1.0)
  double get progress {
    if (maxPoints == 0) return 0.0;
    return (currentPoints / maxPoints).clamp(0.0, 1.0);
  }

  /// Load wallet points data from database
  static Future<WalletPointsData> fromDatabase() async {
    try {
      final res = await Common.userInfoTable.getUserInfoData();
      if (res.isEmpty) return const WalletPointsData.empty();

      final user = res.first;
      final isTierEnabled = await RXP2AppSpecific.isTierLevelOptionEnabled();

      // Get points from user data
      int currentPoints = 0;
      if (user.points != null) {
        currentPoints = int.tryParse(user.points.toString()) ?? 0;
      }

      // Get tier info
      String tierLevel = isTierEnabled ? (user.tierLevel ?? '') : '';

      // Default values - these would typically come from API/config
      int maxPoints = 10000;
      int pointsToNextTier = maxPoints - currentPoints;
      if (pointsToNextTier < 0) pointsToNextTier = 0;

      // Get logo path from theme
      String? logoPath;
      if (ThemeService.isInitialized) {
        logoPath = ThemeService.current.logoTextPath;
      }

      return WalletPointsData(
        currentPoints: currentPoints,
        pointsToNextTier: pointsToNextTier,
        maxPoints: maxPoints,
        tierLevel: tierLevel,
        logoPath: logoPath,
      );
    } catch (e) {
      debugPrint('WalletPointsData.fromDatabase error: $e');
      return const WalletPointsData.empty();
    }
  }
}

/// Wallet Points Card widget - displays points with circular progress
///
/// Based on TwinStars design with:
/// - Club logo and "View History" button
/// - Circular progress ring with crown icon
/// - Points display
/// - Tier progress message
/// - Tier badge at bottom
class WalletPointsCard extends StatefulWidget {
  const WalletPointsCard({
    super.key,
    this.onViewHistory,
  });

  /// Callback when "View History" is tapped
  final VoidCallback? onViewHistory;

  @override
  State<WalletPointsCard> createState() => _WalletPointsCardState();
}

class _WalletPointsCardState extends State<WalletPointsCard> {
  late StreamController<WalletPointsData> _dataStreamController;
  Timer? _dataTimer;

  @override
  void initState() {
    super.initState();
    _dataStreamController = StreamController<WalletPointsData>.broadcast();
    _loadData();
    _dataTimer =
        Timer.periodic(const Duration(seconds: 10), (_) => _loadData());
  }

  Future<void> _loadData() async {
    try {
      final data = await WalletPointsData.fromDatabase();
      if (!_dataStreamController.isClosed) {
        _dataStreamController.add(data);
      }
    } catch (e) {
      debugPrint('WalletPointsCard._loadData error: $e');
    }
  }

  @override
  void dispose() {
    _dataTimer?.cancel();
    if (!_dataStreamController.isClosed) {
      _dataStreamController.close();
    }
    super.dispose();
  }

  // Card background color from theme
  Color get _cardBackgroundColor => AppColors.cardBackground;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<WalletPointsData>(
      stream: _dataStreamController.stream,
      builder: (context, snapshot) {
        final data = snapshot.data ?? const WalletPointsData.empty();

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: _cardBackgroundColor, // Use theme card background
            borderRadius:
                BorderRadius.circular(10), // Consistent 10px corner radius
            boxShadow: [
              BoxShadow(
                color: AppColors.cardShadow.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header row with logo and View History button
              _buildHeader(data),

              // Points display with circular progress
              _buildPointsSection(data),

              // Tier badge at bottom
              if (data.tierLevel.isNotEmpty) _buildTierBadge(data),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(WalletPointsData data) {
    // Get logo from theme
    final logoPath =
        ThemeService.isInitialized ? ThemeService.current.logoTextPath : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Club logo
          if (logoPath != null)
            Image.asset(
              logoPath,
              height: 28,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => _buildDefaultLogo(),
            )
          else
            _buildDefaultLogo(),

          // View History button
          GestureDetector(
            onTap: widget.onViewHistory,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.textPrimary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'View History',
                style: AppTypography.labelMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultLogo() {
    final systemName = ThemeService.isInitialized
        ? ThemeService.current.systemName
        : Constant.systemName;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary,
          ),
          child: const Icon(Icons.star, color: Colors.white, size: 16),
        ),
        const SizedBox(width: 8),
        Text(
          systemName,
          style: AppTypography.titleMedium.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildPointsSection(WalletPointsData data) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // Circular progress indicator
          _buildCircularProgress(data),

          const SizedBox(width: 20),

          // Points info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Points',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${data.currentPoints} Pts',
                  style: AppTypography.headlineLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    fontSize: 32,
                  ),
                ),
                const SizedBox(height: 8),
                RichText(
                  text: TextSpan(
                    style: AppTypography.bodyMedium,
                    children: [
                      TextSpan(
                        text: 'Only ${data.pointsToNextTier} points ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      TextSpan(
                        text: 'away to\nunlock new Tier Level',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircularProgress(WalletPointsData data) {
    return SizedBox(
      width: 100,
      height: 100,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background ring
          CustomPaint(
            size: const Size(100, 100),
            painter: _CircularProgressPainter(
              progress: data.progress,
              backgroundColor: AppColors.surfaceVariant,
              progressColor: AppColors.primary,
              strokeWidth: 10,
            ),
          ),
          // Crown icon in center
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary,
            ),
            child: const Icon(
              Icons.workspace_premium,
              color: Colors.white,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTierBadge(WalletPointsData data) {
    final tierColor = _getTierColor(data.tierLevel);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: tierColor,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.diamond_outlined,
            color: Colors.white,
            size: 22,
          ),
          const SizedBox(width: 8),
          Text(
            '${data.tierLevel} Tier',
            style: AppTypography.titleMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Color _getTierColor(String tier) {
    switch (tier.toUpperCase()) {
      case 'DIAMOND':
        return const Color(0xFFC9A86C); // Gold
      case 'PLATINUM':
        return const Color(0xFF8E8E8E);
      case 'GOLD':
        return const Color(0xFFD4A853);
      case 'SILVER':
        return const Color(0xFFA8A8A8);
      case 'BRONZE':
        return const Color(0xFFCD7F32);
      default:
        return AppColors.primary;
    }
  }
}

/// Custom painter for circular progress
class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color backgroundColor;
  final Color progressColor;
  final double strokeWidth;

  _CircularProgressPainter({
    required this.progress,
    required this.backgroundColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background circle
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, // Start from top
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.progressColor != progressColor;
  }
}
