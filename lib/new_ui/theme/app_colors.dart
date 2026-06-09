import 'package:flutter/material.dart';
import 'package:kbbc/app/constant/asset_images.dart';
import 'theme_service.dart';

/// Color palette for the new UI.
/// Now uses dynamic theming via ThemeService for multi-club support.
class AppColors {
  AppColors._();

  // Helper to get current theme safely
  static bool get _hasTheme => ThemeService.isInitialized;

  // Fallback colors (used before theme is loaded)
  static const Color _fallbackPrimary = Color(0xFF0B3459); // Dark Blue
  static const Color _fallbackBackground =
      Color(0xFFEAF3FB); // Light blue background
  static const Color _fallbackNavBar = Color(0xFF0B3459); // Dark Blue

  // Primary Brand Colors
  static Color get primary =>
      _hasTheme ? ThemeService.current.primary : _fallbackPrimary;
  static Color get primaryLight =>
      _hasTheme ? ThemeService.current.primaryLight : const Color(0xFF1E5A8E);
  static Color get primaryDark =>
      _hasTheme ? ThemeService.current.primaryDark : const Color(0xFF062438);

  // Secondary Brand Colors (for highlights, badges, accents)
  static Color get secondary =>
      _hasTheme ? ThemeService.current.secondary : const Color(0xFFE8F4FA);
  static Color get secondaryLight =>
      _hasTheme ? ThemeService.current.secondaryLight : const Color(0xFFF0F8FC);
  static Color get secondaryDark =>
      _hasTheme ? ThemeService.current.secondaryDark : const Color(0xFFD4ECFA);

  // Background Colors
  static Color get background =>
      _hasTheme ? ThemeService.current.background : _fallbackBackground;
  static Color get surface =>
      _hasTheme ? ThemeService.current.surface : const Color(0xFFFFFFFF);
  static Color get surfaceVariant =>
      _hasTheme ? ThemeService.current.surfaceVariant : const Color(0xFFF0F5F8);

  // Navigation
  static Color get navBar =>
      _hasTheme ? ThemeService.current.navBar : _fallbackNavBar;
  static Color get navBarIcon =>
      _hasTheme ? ThemeService.current.navBarIcon : const Color(0xFFFFFFFF);
  static Color get navBarIconActive => _hasTheme
      ? ThemeService.current.navBarIconActive
      : const Color(0xFFFFD400);

  // Text Colors
  static Color get textPrimary =>
      _hasTheme ? ThemeService.current.textPrimary : const Color(0xFF1A1A1A);
  static Color get textSecondary =>
      _hasTheme ? ThemeService.current.textSecondary : const Color(0xFF666666);
  static Color get textTertiary =>
      _hasTheme ? ThemeService.current.textTertiary : const Color(0xFF999999);
  static Color get textOnPrimary =>
      _hasTheme ? ThemeService.current.textOnPrimary : const Color(0xFFFFFFFF);
  static Color get textOnDark =>
      _hasTheme ? ThemeService.current.textOnDark : const Color(0xFFFFFFFF);

  // Semantic Colors
  static Color get success =>
      _hasTheme ? ThemeService.current.success : const Color(0xFF4CAF50);
  static Color get warning =>
      _hasTheme ? ThemeService.current.warning : const Color(0xFFFF9800);
  static Color get error =>
      _hasTheme ? ThemeService.current.error : const Color(0xFFE53935);
  static Color get info =>
      _hasTheme ? ThemeService.current.info : const Color(0xFF2196F3);

  // Card Colors
  static Color get cardBackground =>
      _hasTheme ? ThemeService.current.cardBackground : const Color(0xFFFFFFFF);
  static Color get cardBorder =>
      _hasTheme ? ThemeService.current.cardBorder : const Color(0xFFE0E0E0);
  static Color get cardShadow =>
      _hasTheme ? ThemeService.current.cardShadow : const Color(0x1A000000);

  // Accent/Highlight
  static Color get accent =>
      _hasTheme ? ThemeService.current.accent : _fallbackPrimary;
  static Color get highlight =>
      _hasTheme ? ThemeService.current.highlight : const Color(0xFFFFF8E7);

  // Gradients
  /// Primary gradient - Golden yellow to light cream (for cards, buttons, etc.)
  static LinearGradient get primaryGradient => _hasTheme
      ? ThemeService.current.primaryGradient
      : const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF4BB58), Color(0xFFFFF4E1)],
        );

  /// Secondary gradient - dark blue gradient option
  static LinearGradient get secondaryGradient => _hasTheme
      ? ThemeService.current.secondaryGradient
      : const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF01244C), Color(0xFF0B3459)],
        );

  /// Card gradient - same as primary gradient (for card backgrounds)
  static LinearGradient get cardGradient => primaryGradient;

  static LinearGradient get darkGradient => _hasTheme
      ? ThemeService.current.darkGradient
      : const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2D2D2D), Color(0xFF1A1A1A)],
        );

  // Dividers
  static Color get divider =>
      _hasTheme ? ThemeService.current.divider : const Color(0xFFE0E0E0);
  static Color get dividerLight =>
      _hasTheme ? ThemeService.current.dividerLight : const Color(0xFFF0F0F0);

  // Badges
  static Color get badgeNew =>
      _hasTheme ? ThemeService.current.badgeNew : const Color(0xFFE53935);
  static Color get badgeExpiring =>
      _hasTheme ? ThemeService.current.badgeExpiring : const Color(0xFFFF9800);
  static Color get badgeAvailable =>
      _hasTheme ? ThemeService.current.badgeAvailable : const Color(0xFF4CAF50);

  // Banner
  static Color get bannerTextBox =>
      _hasTheme ? ThemeService.current.bannerTextBox : const Color(0xFFFFFFFF);

  // ============== Button Styles ==============

  /// Standard button border radius for all buttons
  static const double buttonRadius = 10.0;

  /// Button heights - Small, Medium, Large
  static const double buttonHeightSmall = 36.0;
  static const double buttonHeightMedium = 48.0;
  static const double buttonHeightLarge = 56.0;

  /// Standard button padding
  static const EdgeInsets buttonPaddingSmall =
      EdgeInsets.symmetric(horizontal: 16, vertical: 8);
  static const EdgeInsets buttonPaddingMedium =
      EdgeInsets.symmetric(horizontal: 24, vertical: 12);
  static const EdgeInsets buttonPaddingLarge =
      EdgeInsets.symmetric(horizontal: 32, vertical: 16);

  // Loading/WebView Background
  static String? get loadingBgPath =>
      _hasTheme ? ThemeService.current.loadingBgPath : null;
  static String? get splashBgPath =>
      _hasTheme ? ThemeService.current.splashBgPath : null;
  static String? get webViewBgPath =>
      _hasTheme ? ThemeService.current.webViewBgPath : null;

  /// Fallback path when theme asset is not available
  static const String defaultLoadingBgPath = BrandingAssets.splashFullscreen;
  static const String defaultWebViewBgPath = BrandingAssets.contentBackground;

  // Logo paths for fallback images
  static String? get logoPath =>
      _hasTheme ? ThemeService.current.logoPath : null;
  static String? get splashLogoPath =>
      _hasTheme ? ThemeService.current.splashLogoPath : null;
  static String? get mastheadLogoPath =>
      _hasTheme ? ThemeService.current.mastheadLogoPath : null;
  static String? get memberCardLogoPath =>
      _hasTheme ? ThemeService.current.memberCardLogoPath : null;

  /// Default fallback logo when no theme logo is available
  static const String defaultLogoPath = BrandingAssets.wtlcLogo;
  static const String defaultMastheadLogoPath = BrandingAssets.wtlcWhiteLogo;
  static const String defaultMemberCardLogoPath = BrandingAssets.wtlcLogo;

  // ============== Brightness Detection ==============

  /// Check if the background color is light (for determining icon/text colors)
  static bool get isLightBackground {
    final bgColor = background;
    // Calculate luminance: 0 = dark, 1 = light
    return bgColor.computeLuminance() > 0.5;
  }

  /// Check if the navBar color is light
  static bool get isLightNavBar {
    final navBarColor = navBar;
    return navBarColor.computeLuminance() > 0.5;
  }

  /// Get appropriate text/icon color for use ON the background
  /// Returns dark color for light backgrounds, light color for dark backgrounds
  static Color get textOnBackground =>
      isLightBackground ? textPrimary : textOnDark;

  /// Get appropriate icon color for use ON the background
  static Color get iconOnBackground =>
      isLightBackground ? textPrimary : textOnDark;

  /// Get appropriate text/icon color for use ON the navBar
  static Color get textOnNavBar => isLightNavBar ? textPrimary : textOnDark;

  /// Get appropriate icon color for use ON the navBar
  static Color get iconOnNavBar => isLightNavBar ? textPrimary : textOnDark;
}
