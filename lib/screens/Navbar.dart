import 'package:wtlc/app_imports.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:wtlc/custom-widget-tabs.widget.dart';
import 'package:wtlc/persistentBottomNavigationBar/persistent_tab_view.dart';
import 'package:wtlc/new_ui/theme/theme.dart';
import 'package:wtlc/new_ui/widgets/popups/qr_code_popup.dart';
import 'package:wtlc/app/utils/wallet_utils.dart';

import '../app/constant/strings.dart';
import '../app/presentation/registration/common_registration.dart';
import '../bubble/loginbyData.dart';

/// Helper to get navbar layout values from theme (with fallbacks)
class _NavBarLayout {
  static double get qrButtonSize =>
      ThemeService.isInitialized ? ThemeService.current.qrButtonSize : 71.5;
  static double get qrButtonTopOffset => ThemeService.isInitialized
      ? ThemeService.current.qrButtonTopOffset
      : 45.0; // Moved down 30px (was 75)
  static double get pngAspectRatio => ThemeService.isInitialized
      ? ThemeService.current.navBarPngAspectRatio
      : 2.33;
  static double get pngVerticalShift => ThemeService.isInitialized
      ? ThemeService.current.navBarPngVerticalShift
      : 38.0;
  static double get iconRowHeight => ThemeService.isInitialized
      ? ThemeService.current.navBarIconRowHeight
      : 65.0;
  static double get visiblePadding => ThemeService.isInitialized
      ? ThemeService.current.navBarVisiblePadding
      : 10.0;
  // Strip height - fills gap between PNG and safe area
  static double get stripHeight => 17.5;
  // Strip color - from theme (navBar color)
  static Color get stripColor => ThemeService.isInitialized
      ? ThemeService.current.navBar
      : const Color(0xFF1A1A1A);
  static String get bgPath =>
      ThemeService.isInitialized && ThemeService.current.navBarBgPath != null
          ? ThemeService.current.navBarBgPath!
          : 'assets/new_ui/shapes/nav_bar_bg.png';
  static String get qrPath =>
      ThemeService.isInitialized && ThemeService.current.qrButtonPath != null
          ? ThemeService.current.qrButtonPath!
          : 'assets/new_ui/shapes/qr_button.png';
}

class CustomNavBarWidget extends StatefulWidget {
  const CustomNavBarWidget(
    this.items, {
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    this.hideQr = false,
  });

  final int selectedIndex;
  final List<PersistentBottomNavBarItem> items;
  final ValueChanged<int> onItemSelected;
  final bool hideQr;
  @override
  State<CustomNavBarWidget> createState() => _CustomNavBarWidgetState();
}

class _CustomNavBarWidgetState extends State<CustomNavBarWidget> {
  static bool _isRedirecting = false;

  // Map original 5 indices to new 4-tab layout
  // Original: 0=Home, 1=Profile, 2=MyOffers, 3=WhatsOn, 4=More
  // New layout: Home, WhatsOn, [QR], MyOffers, Profile
  // Display indices: 0, 1, [scanner], 2, 3
  // Actual indices:  0, 3, [scanner], 2, 1

  static List<_NavItemConfig> get _navConfigs => [
        _NavItemConfig(
          svgPath: AppAssets.wtlcNavHome,
          label: Strings.footerTextIndex0,
          originalIndex: 0,
        ),
        _NavItemConfig(
          svgPath: AppAssets.wtlcNavWhatsOn,
          label: Strings.footerTextIndex1,
          originalIndex: 3,
        ),
        // Scanner button is handled separately
        _NavItemConfig(
          svgPath: AppAssets.wtlcNavWallet,
          label: Strings.footerTextIndex2,
          originalIndex: 2, // Maps to My Offers/Rewards
        ),
        _NavItemConfig(
          svgPath: AppAssets.wtlcNavProfile,
          label: Strings.footerTextIndex3,
          originalIndex: 1,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    // Get layout values from theme (club-independent)
    final qrSize = _NavBarLayout.qrButtonSize;
    final qrTopOffset = _NavBarLayout.qrButtonTopOffset;
    final pngAspectRatio = _NavBarLayout.pngAspectRatio;
    final pngVerticalShift = _NavBarLayout.pngVerticalShift;
    final iconRowHeight = _NavBarLayout.iconRowHeight;
    final visiblePadding = _NavBarLayout.visiblePadding;
    final navBarBgPath = _NavBarLayout.bgPath;
    final stripHeight = _NavBarLayout.stripHeight;
    final stripColor = _NavBarLayout.stripColor;

    // PNG dimensions calculated from aspect ratio
    final pngHeight = (screenWidth / pngAspectRatio);
    final navBarHeight = iconRowHeight + visiblePadding + bottomInset;

    // QR button extends above the navbar - calculate how much
    // Add extra offset to position QR higher over the notch
    final qrButtonTop = (qrSize / 2) + qrTopOffset - 5;

    // Total height = navbar + QR button overflow above
    final totalHeight = navBarHeight + qrButtonTop;

    // Position QR button relative to navbar shape to keep them together
    // Navbar shape bottom is at: bottomInset - 80 (negative = extends upward)
    // Shape top would be at: (bottomInset - 80) + pngHeight
    // We want QR button slightly above the shape, centered on notch
    // The notch is at the TOP of the shape, so QR should be just above shape top
    final navbarShapeTop = (bottomInset - 110) + pngHeight;
    final qrButtonFromBottom =
        navbarShapeTop - (qrSize / 2) + 10; // +10 to sit on the notch

    // Toggle to visualize bounds during debugging

    // Outer container includes QR button area for hit testing
    return SizedBox(
      width: screenWidth,
      height: totalHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // === QR BUTTON (hovering over the notch) ===
          // Positioned relative to navbar shape so they move together
         
          // === QR BUTTON (hovering over the notch) ===
          Positioned(
            bottom: navBarHeight - (qrSize / 3),
            left: 0,
            right: 0,
            child: Visibility(
              visible: !widget.hideQr, // hide when needed
              child: Center(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _handleScannerTap(context),
                  child: _QrButton(size: qrSize),
                ),
              ),
            ),
          ),

          // === NAVBAR (at bottom of this container) ===
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: navBarHeight,
            child: Container(
              color: Colors.transparent,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // 1. Safe Area fill (bottom-most, behind everyathing)
                  // if (bottomInset > 0)
                  //   Positioned(
                  //     bottom: 0,
                  //     left: 0,
                  //     right: 0,
                  //     height: bottomInset,
                  //     child: Container(color: stripColor),
                  //   ),

                  // 2. Background strip - only below the PNG black area
                  // Positioned(
                  //   left: 0,
                  //   right: 0,
                  //   bottom: bottomInset,
                  //   height: stripHeight,
                  //   child: Container(color: stripColor),
                  // ),

                  // 3. Custom Shape Background - notch cutout in center
                  Positioned(
                    // bottom: bottomInset -
                    //     110, // Move down (smaller bottom value = lower position)
                    left: 0,
                    right: 0,
                    height: pngHeight,
                    child: IgnorePointer(
                      child: Center(
                        child: CustomPaint(
                          painter: _NavBarShapePainter(
                            color: stripColor,
                            notchRadius: qrSize / 2 +
                                8, // Slightly larger than QR button
                          ),
                          size: Size(screenWidth * 1.2, pngHeight),
                        ),
                      ),
                    ),
                  ),

                  // 4. Icons row
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: bottomInset / 1.5,
                    height: iconRowHeight,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ..._navConfigs.sublist(0, 2).map((config) {
                          final isSelected =
                              widget.selectedIndex == config.originalIndex;
                          return Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () =>
                                  _handleTap(context, config.originalIndex),
                              child: _NavItem(
                                  config: config, isSelected: isSelected),
                            ),
                          );
                        }),
                        const SizedBox(width: 85), // Notch space
                        ..._navConfigs.sublist(2, 4).map((config) {
                          final isSelected =
                              widget.selectedIndex == config.originalIndex;
                          return Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () =>
                                  _handleTap(context, config.originalIndex),
                              child: _NavItem(
                                  config: config, isSelected: isSelected),
                            ),
                          );
                        }),
                      ],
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

  Future<void> _handleTap(BuildContext context, int originalIndex) async {
    if (_isRedirecting) return;

    bool isLoggedIn = await Common.userInfoTable.isRegistered();
    bool isInternet = await RXCommon.isInternetConnected();

    // Profile (1) and MyOffers (2) require login
    if (!isLoggedIn && (originalIndex == 1 || originalIndex == 2)) {
      _isRedirecting = true;
      try {
        if (!context.mounted) return;
        await redirectToRegisterPage(context);
        await Future.delayed(const Duration(milliseconds: 500));
        widget.onItemSelected(0);
      } finally {
        _isRedirecting = false;
      }
    } else {
      String errorMessage = await Common.messageTable.getMessagesByCode('100');
      if (!isInternet && originalIndex == 1) {
        if (!context.mounted) return;
        PopUpWidgets.iosStylePopup(
            context, await RXP2AppSpecific.getSystemName(), errorMessage);
      } else {
        widget.onItemSelected(originalIndex);
      }
    }
  }

  Future<void> _handleScannerTap(BuildContext context) async {
    // Check if user is logged in first
    bool isRegistered = await Common.userInfoTable.isRegistered();
    String isLoggedIn = await Common.userInfoTable.getLoggedInStatus();

    if (!isRegistered) {
      if (!context.mounted) return;
      await redirectToRegisterPage(context);
      return;
    }
    if (isLoggedIn == '0') {
      if (!context.mounted) return;
      await userLogin(context);
      return;
    }
    // Show QR code popup
    if (!context.mounted) return;
    await QrCodePopup.show(
      context,
      onAddToWallet: () => WalletUtils.addPassToWallet(context),
      onRenew: () {
        // TODO: Implement renewal flow
        Navigator.pop(context);
        debugPrint('Renew tapped');
      },
    );
  }
}

/// Configuration for a nav item
class _NavItemConfig {
  final String? svgPath;
  final IconData? icon;
  final String label;
  final int originalIndex;

  _NavItemConfig({
    this.svgPath,
    this.icon,
    required this.label,
    required this.originalIndex,
  });
}

/// Individual nav item widget with TwinStars styling
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.config,
    required this.isSelected,
  });

  final _NavItemConfig config;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final color =
        isSelected ? AppColors.navBarIconActive : AppColors.navBarIcon;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Icon
        if (config.svgPath != null)
          SvgPicture.asset(
            config.svgPath!,
            width: 26,
            height: 26,
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          )
        else if (config.icon != null)
          Icon(
            config.icon,
            size: 26,
            color: color,
          ),
        const SizedBox(height: 6),
        // Label - using theme typography
        Text(
          config.label,
          style: (isSelected
                  ? AppTypography.navLabelActive
                  : AppTypography.navLabel)
              .copyWith(
            color: color,
            fontSize: 11,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

/// QR Scanner button widget - circle with QR icon
class _QrButton extends StatelessWidget {
  const _QrButton({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final iconSize = size * 0.45;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.navBar,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: SvgPicture.asset(
          AppAssets.wtlcNavProfileQr,
          width: iconSize,
          height: iconSize,
          colorFilter: ColorFilter.mode(
            AppColors.navBarIcon,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}

/// Custom painter for navbar background with circular notch cutout
class _NavBarShapePainter extends CustomPainter {
  final Color color;
  final double notchRadius;

  _NavBarShapePainter({
    required this.color,
    required this.notchRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();

    // Corner radius for the navbar (only bottom corners)
    const cornerRadius = 24.0;
    const notchEdgeRadius = 1.0; // Small radius where notch meets straight edge

    // Center X position for the notch
    final centerX = size.width / 2;

    // Start from top-left corner (straight, no rounding)
    path.moveTo(0, 0);

    // Top edge - left side (before notch, leaving space for rounded transition)
    path.lineTo(centerX - notchRadius - notchEdgeRadius, 0);

    // Small rounded transition into the notch (left side)
    path.arcToPoint(
      Offset(centerX - notchRadius, notchEdgeRadius),
      radius: const Radius.circular(notchEdgeRadius),
      clockwise: false,
    );

    // Semicircular notch cutout (concave curve going down and back up)
    path.arcToPoint(
      Offset(centerX + notchRadius, notchEdgeRadius),
      radius: Radius.circular(notchRadius + notchEdgeRadius),
      clockwise: false, // Concave (cuts inward)
    );

    // Small rounded transition out of the notch (right side)
    path.arcToPoint(
      Offset(centerX + notchRadius + notchEdgeRadius, 0),
      radius: const Radius.circular(notchEdgeRadius),
      clockwise: false,
    );

    // Top edge - right side (after notch) - straight to corner
    path.lineTo(size.width, 0);

    // Right edge (straight down)
    path.lineTo(size.width, size.height - cornerRadius);

    // Bottom-right rounded corner
    path.arcToPoint(
      Offset(size.width - cornerRadius, size.height),
      radius: const Radius.circular(cornerRadius),
      clockwise: false,
    );

    // Bottom edge
    path.lineTo(cornerRadius, size.height);

    // Bottom-left rounded corner
    path.arcToPoint(
      Offset(0, size.height - cornerRadius),
      radius: const Radius.circular(cornerRadius),
      clockwise: false,
    );

    // Left edge back to start (straight up)
    path.lineTo(0, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _NavBarShapePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.notchRadius != notchRadius;
  }
}
