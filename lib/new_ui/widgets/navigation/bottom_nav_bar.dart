import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../theme/theme.dart';
import '../../../app/constant/strings.dart';

/// Navigation items for the bottom navigation bar.
enum NavItem {
  home,
  whatsOn,
  scanner, // Center QR scanner button
  myWallet,
  profile,
}

/// Custom bottom navigation bar with floating center QR scanner button.
///
/// Based on TwinStars design with:
/// - Dark background
/// - Gold accent for active state
/// - Floating QR scanner button in center
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.onScannerTap,
  });

  /// Current selected index (0-4, where 2 is the scanner)
  final int currentIndex;

  /// Callback when a nav item is tapped
  final ValueChanged<int> onTap;

  /// Callback when the scanner button is tapped
  final VoidCallback? onScannerTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.navBar,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 70,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Navigation items row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavItemSvg(
                    svgPath: AppAssets.wtlcNavHome,
                    label: Strings.footerTextIndex0,
                    isActive: currentIndex == 0,
                    onTap: () => onTap(0),
                  ),
                  _NavItemSvg(
                    svgPath: AppAssets.wtlcNavWhatsOn,
                    label: Strings.footerTextIndex1,
                    isActive: currentIndex == 1,
                    onTap: () => onTap(1),
                  ),
                  // Empty space for center button
                  const SizedBox(width: 70),
                  _NavItemSvg(
                    svgPath: AppAssets.wtlcNavWallet,
                    label: Strings.footerTextIndex2,
                    isActive: currentIndex == 3,
                    onTap: () => onTap(3),
                  ),
                  _NavItemSvg(
                    svgPath: AppAssets.wtlcNavProfile,
                    label: Strings.footerTextIndex3,
                    isActive: currentIndex == 4,
                    onTap: () => onTap(4),
                  ),
                ],
              ),
              // Floating QR Scanner button
              Positioned(
                top: -21, // Moved 4px down (from -25 to -21)
                left: 0,
                right: 0,
                child: Center(
                  child: _ScannerButton(
                    onTap: onScannerTap ?? () => onTap(2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Individual navigation item widget using SVG icons.
class _NavItemSvg extends StatelessWidget {
  const _NavItemSvg({
    required this.svgPath,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String svgPath;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 70,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: AppTheme.animationFast,
              child: SvgPicture.asset(
                svgPath,
                key: ValueKey('$svgPath-$isActive'),
                width: 26,
                height: 26,
                colorFilter: ColorFilter.mode(
                  isActive ? AppColors.navBarIconActive : AppColors.navBarIcon,
                  BlendMode.srcIn,
                ),
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: AppTheme.animationFast,
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive
                    ? AppColors.navBarIconActive
                    : AppColors.navBarIcon,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}

/// Floating QR Scanner button in the center.
class _ScannerButton extends StatelessWidget {
  const _ScannerButton({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const size = 64.0;
    const iconSize = 28.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.navBar,
          shape: BoxShape.circle,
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
      ),
    );
  }
}
