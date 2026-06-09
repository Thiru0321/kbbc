import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_zxing/flutter_zxing.dart';
import 'package:wtlc/common/zxing_qr_code.dart';
import 'package:rxp2_common/rxcommon.dart';
import 'package:screen_protector/screen_protector.dart';
import 'package:wallet_flow/wallet_flow.dart';
import 'package:wtlc/app/utils/safe_pop.dart';

import '../../../app/constant/asset_images.dart';
import '../../../app/constant/constant.dart';
import '../../../app/constant/deviceappfeatures.dart';
import '../../../common/rxp2appspecific.dart';
import '../../theme/theme.dart';

/// Returns true when "Add to Wallet" is available for this device/app.
/// iOS: device can add passes and DAF_RXPASSWALLET is enabled.
/// Android: DAF_RXPASSWALLET is enabled.
/// Other platforms: false.
Future<bool> isAddToWalletFeatureAvailable() async {
  try {
    if (Platform.isIOS) {
      return await RXP2AppSpecific.applePasskitPlugin.canAddPasses() &&
          await RXP2AppSpecific.isAppFeatureEnabled(
              DeviceAppFeatures.DAF_RXPASSWALLET);
    }
    if (Platform.isAndroid) {
      return await RXP2AppSpecific.isAppFeatureEnabled(
          DeviceAppFeatures.DAF_RXPASSWALLET);
    }
  } catch (e) {
    debugPrint('isAddToWalletFeatureAvailable: $e');
  }
  return false;
}

/// Data model for QR code display
class QrCodeData {
  final String qrData;
  final String memberId;
  final String? memberName;
  final String? tierLevel;
  final String? tierColor;
  final String? validUntil;
  final bool showRenewal;
  final String? renewalMessage;

  const QrCodeData({
    required this.qrData,
    required this.memberId,
    this.memberName,
    this.tierLevel,
    this.tierColor,
    this.validUntil,
    this.showRenewal = false,
    this.renewalMessage,
  });

  const QrCodeData.empty() : this(qrData: '', memberId: '');

  /// Load QR data from database
  static Future<QrCodeData> fromDatabase() async {
    try {
      final res = await Common.userInfoTable.getUserInfoData();
      if (res.isEmpty) return const QrCodeData.empty();

      final user = res.first;
      final qrData = await Common.userInfoTable.getQRCodeData();
      final isTierEnabled = await RXP2AppSpecific.isTierLevelOptionEnabled();
      final showTierBadge =
          isTierEnabled && user.tierLevel != null && user.tierLevel!.isNotEmpty;

      // Format valid until date
      String? validUntil;
      if (user.expiryDate != null && user.expiryDate!.isNotEmpty) {
        try {
          final date = DateTime.parse(user.expiryDate!);
          validUntil = '${date.day} ${_monthName(date.month)} ${date.year}';
        } catch (_) {
          validUntil = user.expiryDate;
        }
      }

      // Check renewal status
      bool showRenewal = false;
      if (user.dueToRenew != null && user.dueToRenew!.toString().isNotEmpty) {
        showRenewal = true;
      }

      return QrCodeData(
        qrData: qrData,
        memberId: user.memberID ?? '',
        memberName: '${user.firstName ?? ''} ${user.lastName ?? ''}'.trim(),
        tierLevel: showTierBadge ? user.tierLevel : '',
        tierColor:
            null, // UserInfoData doesn't have tierColor, use tier name fallback
        validUntil: validUntil,
        showRenewal: showRenewal,
        renewalMessage: 'Oh-Oh! Time to Renew Membership',
      );
    } catch (e) {
      debugPrint('QrCodeData.fromDatabase error: $e');
      return const QrCodeData.empty();
    }
  }

  static String _monthName(int month) {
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

/// Helper to get theme-driven colors for QR popup
class _QrPopupColors {
  /// Background color - beige from theme
  static Color get background => AppColors.background;

  /// Surface color for QR card
  static Color get cardBackground => AppColors.surface;

  /// Primary color (gold)
  static Color get primary => AppColors.primary;

  /// Text colors
  static Color get textPrimary => AppColors.textPrimary;
  static Color get textSecondary => AppColors.textSecondary;

  /// Nav bar color (dark)
  static Color get navBar => AppColors.navBar;

  /// Text on dark
  static Color get textOnDark => AppColors.textOnDark;
}

/// Shows QR code popup when the floating QR button is tapped.
///
/// Features:
/// - Header with club logo
/// - "Scan Your QR Code" title
/// - QR code card with tier badge
/// - Member ID display
/// - Apple/Google Wallet button
/// - Valid until date
/// - Renewal banner (if needed)
/// - Close button
class QrCodePopup extends StatefulWidget {
  const QrCodePopup({
    super.key,
    this.onAddToWallet,
    this.onRenew,
  });

  /// Callback when "Add to Wallet" is tapped
  final VoidCallback? onAddToWallet;

  /// Callback when "Pay Now" (renew) is tapped
  final VoidCallback? onRenew;

  /// Show the QR code popup
  static Future<void> show(
    BuildContext context, {
    VoidCallback? onAddToWallet,
    VoidCallback? onRenew,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => QrCodePopup(
        onAddToWallet: onAddToWallet,
        onRenew: onRenew,
      ),
    );
  }

  @override
  State<QrCodePopup> createState() => _QrCodePopupState();
}

class _QrCodePopupState extends State<QrCodePopup> {
  late StreamController<QrCodeData> _dataStreamController;
  Timer? _dataTimer;
  bool _isAddToWalletAvailable = false;

  @override
  void initState() {
    super.initState();
    _dataStreamController = StreamController<QrCodeData>.broadcast();
    _loadData();
    _loadAddToWalletAvailability();
    _dataTimer =
        Timer.periodic(const Duration(seconds: 10), (_) => _loadData());
    _enableScreenProtection();
  }

  Future<void> _loadAddToWalletAvailability() async {
    final available = await isAddToWalletFeatureAvailable();
    if (mounted) {
      setState(() => _isAddToWalletAvailable = available);
    }
  }

  Future<void> _loadData() async {
    try {
      final data = await QrCodeData.fromDatabase();
      if (!_dataStreamController.isClosed) {
        _dataStreamController.add(data);
      }
    } catch (e) {
      debugPrint('QrCodePopup._loadData error: $e');
    }
  }

  @override
  void dispose() {
    _disableScreenProtection();
    _dataTimer?.cancel();
    if (!_dataStreamController.isClosed) {
      _dataStreamController.close();
    }
    super.dispose();
  }

  /// Enable screen protection for both Android and iOS
  Future<void> _enableScreenProtection() async {
    await ScreenProtector.preventScreenshotOn();
    await ScreenProtector.protectDataLeakageOn();
    await ScreenProtector.protectDataLeakageWithBlur();
  }

  /// Disable screen protection
  Future<void> _disableScreenProtection() async {
    await ScreenProtector.preventScreenshotOff();
    await ScreenProtector.protectDataLeakageOff();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: SafeArea(
        bottom: Platform.isIOS ? false : true,
        child: Container(
          height: screenHeight,
          decoration: const BoxDecoration(
            color: Color(0xFFEBF3FA),
          ),
          child: StreamBuilder<QrCodeData>(
            stream: _dataStreamController.stream,
            builder: (context, snapshot) {
              final qrData = snapshot.data ?? const QrCodeData.empty();

              return Column(
                children: [
                  // Top spacing to move content down
                  const SizedBox(height: 50),

                  // Header with logo - positioned naturally
                  _buildHeader(context),

                  // Scrollable content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          const SizedBox(height: 12),

                          // Title — Figma: 18px, weight 600, #000000
                          Text(
                            'Scan Your QR Code',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: 18,
                              fontVariations: const [
                                FontVariation('wght', 700)
                              ],
                              color: const Color(0xFF000000),
                            ),
                          ),

                          const SizedBox(height: 6),

                          // Subtitle — Figma: 16px, weight 400, #414141, line-height 22px
                          SizedBox(
                            width: 288,
                            child: Text(
                              'Simply scan this QR code at the venue kiosk to access your profile and enjoy a faster check-in.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                fontSize: 16,
                                fontVariations: const [
                                  FontVariation('wght', 400)
                                ],
                                color: const Color(0xFF414141),
                                height: 1.375,
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          // QR Code Card — Figma: 250px wide, centered
                          _buildQrCard(qrData),

                          const SizedBox(height: 10),

                          // Add to Wallet button — Figma: 248px × 48px
                          if (_isAddToWalletAvailable &&
                              widget.onAddToWallet != null) ...[
                            SizedBox(
                              width: 248,
                              height: 48,
                              child: _buildWalletButton(),
                            ),
                            const SizedBox(height: 10),
                          ],

                          // Valid Until
                          if (qrData.validUntil != null &&
                              qrData.validUntil!.isNotEmpty)
                            _buildValidUntil(qrData.validUntil!),

                          const SizedBox(height: 12),

                          // Renewal banner
                          if (qrData.showRenewal) _buildRenewalBanner(qrData),

                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),

                  // Close button at bottom
                  _buildCloseButton(context),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Use regular logo (not white logo) for QR popup
    final logoPath = AppColors.logoPath ?? BrandingAssets.wtlcLogo;

    return Container(
      width: screenWidth,
      padding: const EdgeInsets.only(
        top: 16,
        bottom: 16,
      ),
      color: Colors.transparent, // Transparent - light background shows through
      child: Center(
        child: _buildLogoImage(logoPath),
      ),
    );
  }

  Widget _buildLogoImage(String path) {
    if (path.endsWith('.svg')) {
      return SvgPicture.asset(
        path,
        height: 64, // Doubled from 32
        width: 64,
      );
    }
    return Image.asset(
      path,
      height: 64, // Doubled from 32
      width: 64,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => _buildDefaultLogo(),
    );
  }

  Widget _buildDefaultLogo() {
    return Container(
      width: 64, // Updated to match new logo size
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primaryDark,
          ],
        ),
        border: Border.all(
          color: AppColors.primaryDark,
          width: 2,
        ),
      ),
      child: const Icon(
        Icons.star,
        color: Colors.white,
        size: 48,
      ),
    );
  }

  Widget _buildQrCard(QrCodeData data) {
    final tierColor = _getTierColor(data.tierLevel, data.tierColor);

    return Container(
      width: 250,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 4,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Tier badge — Figma: 250×41.63, icon 22px, gap 15px, text 22px w600
          if (data.tierLevel != null && data.tierLevel!.isNotEmpty)
            Container(
              width: double.infinity,
              height: 42,
              decoration: BoxDecoration(
                color: tierColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(5),
                  topRight: Radius.circular(5),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.workspace_premium,
                    color: Colors.white,
                    size: 22,
                  ),
                  const SizedBox(width: 15),
                  Text(
                    data.tierLevel!,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: 22,
                      fontVariations: const [FontVariation('wght', 600)],
                      color: Colors.white,
                      height: 1.36,
                    ),
                  ),
                ],
              ),
            ),

          // QR Code — Figma: 212×222, border-radius 5px
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 14),
            child: data.qrData.isNotEmpty
                ? ZxingQrImage(
                    data: data.qrData,
                    size: 212,
                    eccLevel: EccLevel.high,
                  )
                : Container(
                    width: 212,
                    height: 212,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.qr_code_2,
                        size: 106,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
          ),

          // Member ID — Figma: icon 32px, gap 10px, text 28px w600
          Visibility(
            visible: data.memberId.isNotEmpty,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    AppAssets.wtlcFormId,
                    width: 32,
                    height: 32,
                    colorFilter: const ColorFilter.mode(
                      Color(0xFF000000),
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    data.memberId,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: 28,
                      fontVariations: const [FontVariation('wght', 600)],
                      color: const Color(0xFF000000),
                      height: 1.36,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Get tier color - first try from data (server), then by name, then theme primary
  Color _getTierColor(String? tier, String? tierColorHex) {
    // First: try to use tier color from server data
    if (tierColorHex != null && tierColorHex.isNotEmpty) {
      try {
        String hex = tierColorHex.replaceFirst('#', '');
        if (hex.length == 6) hex = 'FF$hex';
        return Color(int.parse(hex, radix: 16));
      } catch (_) {}
    }

    // Second: fallback to known tier names
    if (tier != null) {
      switch (tier.toUpperCase()) {
        case 'DIAMOND':
          return const Color(0xFFC9A86C); // Gold/Diamond
        case 'PLATINUM':
          return const Color(0xFF8E8E8E); // Platinum gray
        case 'GOLD':
          return const Color(0xFFD4A853); // Gold
        case 'SILVER':
          return const Color(0xFFA8A8A8); // Silver
        case 'BRONZE':
          return const Color(0xFFCD7F32); // Bronze
      }
    }

    // Third: use theme primary color
    return _QrPopupColors.primary;
  }

  Widget _buildWalletButton() {
    // Use platform-specific official wallet buttons from wallet_flow package
    if (Platform.isIOS) {
      return _buildAppleWalletButton();
    } else if (Platform.isAndroid) {
      return _buildGooglePayButton();
    }

    // Fallback for other platforms
    return _buildGenericWalletButton();
  }

  /// Official Apple Wallet button using wallet_flow package
  /// Reference: https://developer.apple.com/design/human-interface-guidelines/wallet
  Widget _buildAppleWalletButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: AddCardToWalletButton.apple(
        onPressed: widget.onAddToWallet,
      ),
    );
  }

  /// Official Google Wallet button using wallet_flow package
  /// Reference: https://developers.google.com/pay/passes/guides/get-started/implementing-the-api/save-to-google-pay-button
  Widget _buildGooglePayButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: AddCardToWalletButton.google(
        onPressed: widget.onAddToWallet,
      ),
    );
  }

  /// Generic wallet button for non-iOS/Android platforms
  Widget _buildGenericWalletButton() {
    return GestureDetector(
      onTap: widget.onAddToWallet,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: _QrPopupColors.navBar,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.account_balance_wallet,
              color: Colors.white,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'Add to Wallet',
              style: AppTypography.titleMedium.copyWith(
                fontVariations: const [FontVariation('wght', 600)],
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildValidUntil(String date) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'Valid Until ',
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 16,
              fontVariations: const [FontVariation('wght', 400)],
              color: _QrPopupColors.textSecondary,
            ),
          ),
          TextSpan(
            text: date,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 22,
              fontVariations: const [FontVariation('wght', 700)],
              color: _QrPopupColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRenewalBanner(QrCodeData data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _QrPopupColors.navBar, // Dark nav bar color from theme
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          // Coins icon - uses theme primary (gold)
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _QrPopupColors.primary.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.monetization_on,
              color: _QrPopupColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),

          // Message
          Expanded(
            child: Text(
              data.renewalMessage ?? 'Oh-Oh! Time to Renew Membership',
              style: AppTypography.bodyMedium.copyWith(
                color: _QrPopupColors.textOnDark,
              ),
            ),
          ),

          // Pay Now button
          GestureDetector(
            onTap: widget.onRenew,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _QrPopupColors.cardBackground,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Pay Now',
                style: AppTypography.labelLarge.copyWith(
                  fontVariations: const [FontVariation('wght', 700)],
                  color: _QrPopupColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCloseButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 40),
      child: GestureDetector(
        onTap: () => safePop(context),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: _QrPopupColors.navBar, // Dark color from theme
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            Icons.close,
            color: _QrPopupColors.textOnDark,
            size: 28,
          ),
        ),
      ),
    );
  }
}

