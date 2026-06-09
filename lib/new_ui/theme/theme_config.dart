import 'package:flutter/material.dart';

/// Configuration model for dynamic theming per client/club.
/// Can be loaded from remote JSON or local defaults.
class ThemeConfig {
  final String systemId;
  final String systemName;
  
  // Primary Brand Colors
  final Color primary;
  final Color primaryLight;
  final Color primaryDark;
  
  // Secondary Brand Colors
  final Color secondary;
  final Color secondaryLight;
  final Color secondaryDark;
  
  // Background Colors
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  
  // Navigation
  final Color navBar;
  final Color navBarIcon;
  final Color navBarIconActive;
  
  // Text Colors
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textOnPrimary;
  final Color textOnDark;
  
  // Semantic Colors
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  
  // Card Colors
  final Color cardBackground;
  final Color cardBorder;
  final Color cardShadow;
  
  // Accent/Highlight
  final Color accent;
  final Color highlight;
  
  // Dividers
  final Color divider;
  final Color dividerLight;
  
  // Badges
  final Color badgeNew;
  final Color badgeExpiring;
  final Color badgeAvailable;
  
  // Banner
  final Color bannerTextBox; // Background color for banner caption box
  
  // Service Card Gradient (for Member Services panel)
  final Color serviceCardGradientStart;
  final Color serviceCardGradientEnd;
  
  // Primary Gradient Colors (for cards, buttons, etc.)
  final Color primaryGradientStart;
  final Color primaryGradientEnd;
  
  // Secondary Gradient Colors (optional, for variety)
  final Color secondaryGradientStart;
  final Color secondaryGradientEnd;
  
  // Assets
  final String? logoPath;
  final String? logoTextPath;      // Logo text image (e.g., "TwinStars LEISURE GROUP")
  final String? splashLogoPath;    // Logo for splash screen
  final String? splashBgPath;      // Full splash screen background image
  final String? loadingBgPath;     // Loading screen background image
  final String? headerBgPath;      // Header background PNG
  final String? mastheadLogoPath;  // Logo for masthead/header
  final String? memberCardLogoPath; // Logo for membership card
  final String? navBarBgPath;
  final String? qrButtonPath;
  final String? webViewBgPath;     // Background image for webviews (registration, etc.)
  
  // Navbar Layout Configuration
  final double qrButtonSize;           // Size of QR button (default 71.5 = 110% of 65)
  final double qrButtonTopOffset;      // How far up the QR button sits (default 75)
  final double navBarPngAspectRatio;   // Width/Height ratio of nav bar PNG (default 2.33)
  final double navBarPngVerticalShift; // How far down PNG shifts to meet black area (default 38)
  final double navBarIconRowHeight;    // Height of the icon row (default 60)
  final double navBarVisiblePadding;   // Extra padding above icon row (default 10)
  
  // Font
  final String fontFamily;
  
  // Layout Configuration for Home Page Sections
  // 'vertical' = full-width cards stacked vertically (default)
  // 'horizontal' = smaller cards in horizontal scrollable list
  final String rewardsLayout;  // Layout for My Rewards section
  final String gamesLayout;    // Layout for Play to Win section

  const ThemeConfig({
    required this.systemId,
    required this.systemName,
    required this.primary,
    required this.primaryLight,
    required this.primaryDark,
    required this.secondary,
    required this.secondaryLight,
    required this.secondaryDark,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.navBar,
    required this.navBarIcon,
    required this.navBarIconActive,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textOnPrimary,
    required this.textOnDark,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.cardBackground,
    required this.cardBorder,
    required this.cardShadow,
    required this.accent,
    required this.highlight,
    required this.divider,
    required this.dividerLight,
    required this.badgeNew,
    required this.badgeExpiring,
    required this.badgeAvailable,
    required this.bannerTextBox,
    required this.serviceCardGradientStart,
    required this.serviceCardGradientEnd,
    required this.primaryGradientStart,
    required this.primaryGradientEnd,
    required this.secondaryGradientStart,
    required this.secondaryGradientEnd,
    this.logoPath,
    this.logoTextPath,
    this.splashLogoPath,
    this.splashBgPath,
    this.loadingBgPath,
    this.headerBgPath,
    this.mastheadLogoPath,
    this.memberCardLogoPath,
    this.navBarBgPath,
    this.qrButtonPath,
    this.webViewBgPath,
    this.qrButtonSize = 71.5,
    this.qrButtonTopOffset = 45.0, // Moved down 30px from original 75
    this.navBarPngAspectRatio = 2.33,
    this.navBarPngVerticalShift = 38.0,
    this.navBarIconRowHeight = 60.0,
    this.navBarVisiblePadding = 10.0,
    this.fontFamily = 'NunitoSans',
    this.rewardsLayout = 'horizontal',
    this.gamesLayout = 'horizontal',
  });

  /// Create ThemeConfig from JSON map (for remote loading)
  factory ThemeConfig.fromJson(Map<String, dynamic> json) {
    return ThemeConfig(
      systemId: json['systemId'] ?? 'default',
      systemName: json['systemName'] ?? 'Club App',
      primary: _colorFromHex(json['primary'] ?? '#D4A853'),
      primaryLight: _colorFromHex(json['primaryLight'] ?? '#E8C97A'),
      primaryDark: _colorFromHex(json['primaryDark'] ?? '#B8923D'),
      secondary: _colorFromHex(json['secondary'] ?? '#FFF8E7'),
      secondaryLight: _colorFromHex(json['secondaryLight'] ?? '#FFFDF5'),
      secondaryDark: _colorFromHex(json['secondaryDark'] ?? '#F5ECD4'),
      background: _colorFromHex(json['background'] ?? '#F5F0E8'),
      surface: _colorFromHex(json['surface'] ?? '#FFFFFF'),
      surfaceVariant: _colorFromHex(json['surfaceVariant'] ?? '#FAF7F2'),
      navBar: _colorFromHex(json['navBar'] ?? '#1A1A1A'),
      navBarIcon: _colorFromHex(json['navBarIcon'] ?? '#FFFFFF'),
      navBarIconActive: _colorFromHex(json['navBarIconActive'] ?? '#D4A853'),
      textPrimary: _colorFromHex(json['textPrimary'] ?? '#1A1A1A'),
      textSecondary: _colorFromHex(json['textSecondary'] ?? '#666666'),
      textTertiary: _colorFromHex(json['textTertiary'] ?? '#999999'),
      textOnPrimary: _colorFromHex(json['textOnPrimary'] ?? '#FFFFFF'),
      textOnDark: _colorFromHex(json['textOnDark'] ?? '#FFFFFF'),
      success: _colorFromHex(json['success'] ?? '#4CAF50'),
      warning: _colorFromHex(json['warning'] ?? '#FF9800'),
      error: _colorFromHex(json['error'] ?? '#E53935'),
      info: _colorFromHex(json['info'] ?? '#2196F3'),
      cardBackground: _colorFromHex(json['cardBackground'] ?? '#FBF8F3'), // Light cream to complement beige background
      cardBorder: _colorFromHex(json['cardBorder'] ?? '#E0E0E0'),
      cardShadow: _colorFromHex(json['cardShadow'] ?? '#1A000000'),
      accent: _colorFromHex(json['accent'] ?? '#D4A853'),
      highlight: _colorFromHex(json['highlight'] ?? '#FFF8E7'),
      divider: _colorFromHex(json['divider'] ?? '#E0E0E0'),
      dividerLight: _colorFromHex(json['dividerLight'] ?? '#F0F0F0'),
      badgeNew: _colorFromHex(json['badgeNew'] ?? '#E53935'),
      badgeExpiring: _colorFromHex(json['badgeExpiring'] ?? '#FF9800'),
      badgeAvailable: _colorFromHex(json['badgeAvailable'] ?? '#4CAF50'),
      bannerTextBox: _colorFromHex(json['bannerTextBox'] ?? '#FFFFFF'),
      serviceCardGradientStart: _colorFromHex(json['serviceCardGradientStart'] ?? '#E8D9A0'),
      serviceCardGradientEnd: _colorFromHex(json['serviceCardGradientEnd'] ?? '#D4C078'),
      primaryGradientStart: _colorFromHex(json['primaryGradientStart'] ?? '#F4BB58'),
      primaryGradientEnd: _colorFromHex(json['primaryGradientEnd'] ?? '#FFF4E1'),
      secondaryGradientStart: _colorFromHex(json['secondaryGradientStart'] ?? '#E8C97A'),
      secondaryGradientEnd: _colorFromHex(json['secondaryGradientEnd'] ?? '#D4A853'),
      logoPath: json['logoPath'],
      logoTextPath: json['logoTextPath'],
      splashLogoPath: json['splashLogoPath'],
      splashBgPath: json['splashBgPath'],
      loadingBgPath: json['loadingBgPath'],
      headerBgPath: json['headerBgPath'],
      mastheadLogoPath: json['mastheadLogoPath'],
      memberCardLogoPath: json['memberCardLogoPath'],
      navBarBgPath: json['navBarBgPath'],
      qrButtonPath: json['qrButtonPath'],
      webViewBgPath: json['webViewBgPath'],
      qrButtonSize: (json['qrButtonSize'] ?? 71.5).toDouble(),
      qrButtonTopOffset: (json['qrButtonTopOffset'] ?? 75.0).toDouble(),
      navBarPngAspectRatio: (json['navBarPngAspectRatio'] ?? 2.33).toDouble(),
      navBarPngVerticalShift: (json['navBarPngVerticalShift'] ?? 38.0).toDouble(),
      navBarIconRowHeight: (json['navBarIconRowHeight'] ?? 60.0).toDouble(),
      navBarVisiblePadding: (json['navBarVisiblePadding'] ?? 10.0).toDouble(),
      fontFamily: json['fontFamily'] ?? 'NunitoSans',
      rewardsLayout: json['rewardsLayout'] ?? 'horizontal',
      gamesLayout: json['gamesLayout'] ?? 'horizontal',
    );
  }

  /// Convert to JSON map (for caching)
  Map<String, dynamic> toJson() {
    return {
      'systemId': systemId,
      'systemName': systemName,
      'primary': _colorToHex(primary),
      'primaryLight': _colorToHex(primaryLight),
      'primaryDark': _colorToHex(primaryDark),
      'secondary': _colorToHex(secondary),
      'secondaryLight': _colorToHex(secondaryLight),
      'secondaryDark': _colorToHex(secondaryDark),
      'background': _colorToHex(background),
      'surface': _colorToHex(surface),
      'surfaceVariant': _colorToHex(surfaceVariant),
      'navBar': _colorToHex(navBar),
      'navBarIcon': _colorToHex(navBarIcon),
      'navBarIconActive': _colorToHex(navBarIconActive),
      'textPrimary': _colorToHex(textPrimary),
      'textSecondary': _colorToHex(textSecondary),
      'textTertiary': _colorToHex(textTertiary),
      'textOnPrimary': _colorToHex(textOnPrimary),
      'textOnDark': _colorToHex(textOnDark),
      'success': _colorToHex(success),
      'warning': _colorToHex(warning),
      'error': _colorToHex(error),
      'info': _colorToHex(info),
      'cardBackground': _colorToHex(cardBackground),
      'cardBorder': _colorToHex(cardBorder),
      'cardShadow': _colorToHex(cardShadow),
      'accent': _colorToHex(accent),
      'highlight': _colorToHex(highlight),
      'divider': _colorToHex(divider),
      'dividerLight': _colorToHex(dividerLight),
      'badgeNew': _colorToHex(badgeNew),
      'badgeExpiring': _colorToHex(badgeExpiring),
      'badgeAvailable': _colorToHex(badgeAvailable),
      'bannerTextBox': _colorToHex(bannerTextBox),
      'serviceCardGradientStart': _colorToHex(serviceCardGradientStart),
      'serviceCardGradientEnd': _colorToHex(serviceCardGradientEnd),
      'primaryGradientStart': _colorToHex(primaryGradientStart),
      'primaryGradientEnd': _colorToHex(primaryGradientEnd),
      'secondaryGradientStart': _colorToHex(secondaryGradientStart),
      'secondaryGradientEnd': _colorToHex(secondaryGradientEnd),
      'logoPath': logoPath,
      'logoTextPath': logoTextPath,
      'splashLogoPath': splashLogoPath,
      'splashBgPath': splashBgPath,
      'loadingBgPath': loadingBgPath,
      'headerBgPath': headerBgPath,
      'mastheadLogoPath': mastheadLogoPath,
      'memberCardLogoPath': memberCardLogoPath,
      'navBarBgPath': navBarBgPath,
      'qrButtonPath': qrButtonPath,
      'webViewBgPath': webViewBgPath,
      'qrButtonSize': qrButtonSize,
      'qrButtonTopOffset': qrButtonTopOffset,
      'navBarPngAspectRatio': navBarPngAspectRatio,
      'navBarPngVerticalShift': navBarPngVerticalShift,
      'navBarIconRowHeight': navBarIconRowHeight,
      'navBarVisiblePadding': navBarVisiblePadding,
      'fontFamily': fontFamily,
      'rewardsLayout': rewardsLayout,
      'gamesLayout': gamesLayout,
    };
  }

  /// Parse hex color string to Color
  static Color _colorFromHex(String hex) {
    hex = hex.replaceFirst('#', '');
    if (hex.length == 6) {
      hex = 'FF$hex'; // Add alpha if not present
    }
    return Color(int.parse(hex, radix: 16));
  }

  /// Convert Color to hex string
  static String _colorToHex(Color color) {
    return '#${color.value.toRadixString(16).padLeft(8, '0').toUpperCase()}';
  }

  /// Computed gradients
  /// Primary gradient - F4BB58 to FFF4E1 (for cards, buttons, etc.)
  LinearGradient get primaryGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryGradientStart, primaryGradientEnd],
  );

  /// Secondary gradient - alternative gradient option
  LinearGradient get secondaryGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondaryGradientStart, secondaryGradientEnd],
  );

  /// Card gradient - same as primary gradient (for card backgrounds)
  LinearGradient get cardGradient => primaryGradient;

  LinearGradient get darkGradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [navBar.withValues(alpha: 0.9), navBar],
  );

  /// Gradient for service cards in Member Services panel
  LinearGradient get serviceCardGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [serviceCardGradientStart, serviceCardGradientEnd],
  );
  
  /// Layout helpers
  bool get isRewardsHorizontal => rewardsLayout.toLowerCase() == 'horizontal';
  bool get isGamesHorizontal => gamesLayout.toLowerCase() == 'horizontal';
}
