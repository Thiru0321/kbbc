import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wtlc/app/config/app_config.dart';
import 'theme_config.dart';

/// Service to manage dynamic theming.
/// Loads theme configuration from remote server or falls back to defaults.
class ThemeService {
  static ThemeService? _instance;
  static ThemeConfig? _currentTheme;

  ThemeService._();

  static ThemeService get instance {
    _instance ??= ThemeService._();
    return _instance!;
  }

  /// Get current theme (must be initialized first)
  static ThemeConfig get current {
    if (_currentTheme == null) {
      throw StateError(
          'ThemeService not initialized. Call initialize() first.');
    }
    return _currentTheme!;
  }

  /// Check if theme is loaded
  static bool get isInitialized => _currentTheme != null;

  /// Initialize theme service - call this early in app startup
  static Future<void> initialize() async {
    if (_currentTheme != null) return;

    try {
      // Try to load from cache first for fast startup
      final cached = await _loadFromCache();
      if (cached != null) {
        _currentTheme = cached;
        if (kDebugMode) {
          debugPrint('ThemeService: Loaded theme from cache');
        }
      }

      // Then try to fetch fresh config from server (in background)
      _fetchAndUpdateTheme();

      // If no cache, use defaults
      if (_currentTheme == null) {
        _currentTheme = _getDefaultTheme();
        if (kDebugMode) {
          debugPrint('ThemeService: Using default theme');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('ThemeService: Error initializing - $e');
      }
      _currentTheme = _getDefaultTheme();
    }
  }

  /// Fetch theme from remote server and update
  static Future<void> _fetchAndUpdateTheme() async {
    try {
      final systemId = AppConfig.systemID;
      final baseUrl = AppConfig.storage;
      final themeUrl = '$baseUrl/config/theme.json';

      if (kDebugMode) {
        debugPrint('ThemeService: Fetching theme from $themeUrl');
      }

      final response = await http
          .get(
            Uri.parse(themeUrl),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final theme = ThemeConfig.fromJson({
          ...json,
          'systemId': systemId,
        });

        _currentTheme = theme;
        await _saveToCache(theme);

        if (kDebugMode) {
          debugPrint('ThemeService: Loaded theme from server for $systemId');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('ThemeService: Could not fetch remote theme - $e');
      }
      // Keep using cached/default theme
    }
  }

  /// Force refresh theme from server
  static Future<void> refresh() async {
    await _fetchAndUpdateTheme();
  }

  /// Load theme from local cache
  static Future<ThemeConfig?> _loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString('theme_config_${AppConfig.systemID}');
      if (jsonStr != null) {
        final json = jsonDecode(jsonStr) as Map<String, dynamic>;
        return ThemeConfig.fromJson(json);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('ThemeService: Error loading from cache - $e');
      }
    }
    return null;
  }

  /// Save theme to local cache
  static Future<void> _saveToCache(ThemeConfig theme) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = jsonEncode(theme.toJson());
      await prefs.setString('theme_config_${AppConfig.systemID}', jsonStr);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('ThemeService: Error saving to cache - $e');
      }
    }
  }

  /// Get default theme based on system ID
  static ThemeConfig _getDefaultTheme() {
    final systemId = AppConfig.systemID;

    // Return different defaults based on system ID
    switch (systemId.toLowerCase()) {
      case 'wtlc':
      case 'ksharks':
      case 'venuemetro':
        return _wtlcTheme();
      case 'twinstars':
        return _twinstarsTheme();
      case 'revenuemetro':
        return _revenueMetroTheme();
      default:
        return _wtlcTheme();
    }
  }

  /// WTLC default theme (Dark Blue)
  /// Also used by KSharks and VenueMetro
  static ThemeConfig _wtlcTheme() {
    return ThemeConfig(
      systemId: AppConfig.systemID,
      systemName: AppConfig.systemName,
      fontFamily: 'NunitoSans', // Variable font
      primary: const Color(0xFF0B3459), // Dark Blue
      primaryLight: const Color(0xFF1E5A8E),
      primaryDark: const Color(0xFF062438),
      secondary: const Color(0xFFE8F4FA), // Light blue/highlight
      secondaryLight: const Color(0xFFF0F8FC), // Very light blue
      secondaryDark: const Color(0xFFD4ECFA), // Slightly darker blue
      background: const Color(0xFFEAF3FB), // Light blue background
      surface: const Color(0xFFFFFFFF),
      surfaceVariant: const Color(0xFFF0F5F8),
      navBar: const Color(0xFF0B3459), // Dark Blue (same as primary)
      navBarIcon: const Color(0xFFFFFFFF),
      navBarIconActive: const Color(0xFFFFD400), // Bright yellow for active
      textPrimary: const Color(0xFF1A1A1A),
      textSecondary: const Color(0xFF666666),
      textTertiary: const Color(0xFF999999),
      textOnPrimary: const Color(0xFFFFFFFF),
      textOnDark: const Color(0xFFFFFFFF),
      success: const Color(0xFF4CAF50),
      warning: const Color(0xFFFF9800),
      error: const Color(0xFFE53935),
      info: const Color(0xFF2196F3),
      cardBackground: const Color(0xFFFFFFFF),
      cardBorder: const Color(0xFFE0E0E0),
      cardShadow: const Color(0x1A000000),
      accent: const Color(0xFF0B3459), // Dark Blue
      highlight: const Color(0xFFE8F4FA), // Light blue
      divider: const Color(0xFFE0E0E0),
      dividerLight: const Color(0xFFF0F0F0),
      badgeNew: const Color(0xFFE53935),
      badgeExpiring: const Color(0xFFFF9800),
      badgeAvailable: const Color(0xFF4CAF50),
      bannerTextBox: const Color(0xFFFFFFFF), // White background for banner text box
      serviceCardGradientStart: const Color(0xFFE8D9A0),
      serviceCardGradientEnd: const Color(0xFFD4C078),
      primaryGradientStart: const Color(0xFFF4BB58), // Golden yellow
      primaryGradientEnd: const Color(0xFFFFF4E1), // Light cream
      secondaryGradientStart: const Color(0xFF01244C), // Dark blue
      secondaryGradientEnd: const Color(0xFF0B3459), // Darker blue
      // Default logo assets
      logoPath: 'assets/common/wtlc_logo.svg',
      logoTextPath: null,
      headerBgPath: 'assets/images/header/topheader.png',
      mastheadLogoPath: 'assets/common/wtlc_white_logo.svg',
      memberCardLogoPath: 'assets/common/wtlc_white_logo.svg', // Use white logo for membership card
      // Splash/Loading screen assets
      splashLogoPath: 'assets/common/wtlc_white_logo.svg',
      splashBgPath: 'assets/common/splash_fullscreen.png',
      loadingBgPath:
          'assets/common/splashBgloading.png', // Loading screen background
      webViewBgPath: null, // Use theme background color instead of image
    );
  }

  /// TwinStars theme (same as WTLC for now)
  static ThemeConfig _twinstarsTheme() {
    return _wtlcTheme();
  }

  /// Revenue Metro theme (Blue theme)
  static ThemeConfig _revenueMetroTheme() {
    return ThemeConfig(
      systemId: AppConfig.systemID,
      systemName: AppConfig.systemName,
      primary: const Color(0xFF0082BA), // Blue
      primaryLight: const Color(0xFF29A3D6),
      primaryDark: const Color(0xFF006090),
      secondary: const Color(0xFFE8F4FA), // Light blue/highlight
      secondaryLight: const Color(0xFFF0F8FC), // Very light blue
      secondaryDark: const Color(0xFFD4ECFA), // Slightly darker blue
      background: const Color(0xFFF5F8FA),
      surface: const Color(0xFFFFFFFF),
      surfaceVariant: const Color(0xFFF0F5F8),
      navBar: const Color(0xFF004966), // Dark Blue
      navBarIcon: const Color(0xFFFFFFFF),
      navBarIconActive: const Color(0xFF29A3D6),
      textPrimary: const Color(0xFF1A1A1A),
      textSecondary: const Color(0xFF666666),
      textTertiary: const Color(0xFF999999),
      textOnPrimary: const Color(0xFFFFFFFF),
      textOnDark: const Color(0xFFFFFFFF),
      success: const Color(0xFF4CAF50),
      warning: const Color(0xFFFF9800),
      error: const Color(0xFFE53935),
      info: const Color(0xFF2196F3),
      cardBackground: const Color(0xFFFFFFFF),
      cardBorder: const Color(0xFFE0E0E0),
      cardShadow: const Color(0x1A000000),
      accent: const Color(0xFF0082BA),
      highlight: const Color(0xFFE8F4FA),
      divider: const Color(0xFFE0E0E0),
      dividerLight: const Color(0xFFF0F0F0),
      badgeNew: const Color(0xFFE53935),
      badgeExpiring: const Color(0xFFFF9800),
      badgeAvailable: const Color(0xFF4CAF50),
      bannerTextBox: const Color(0xFFFFFFFF), // White background for banner text box
      serviceCardGradientStart: const Color(0xFFE8D9A0),
      serviceCardGradientEnd: const Color(0xFFD4C078),
      primaryGradientStart: const Color(0xFFF4BB58), // Golden yellow
      primaryGradientEnd: const Color(0xFFFFF4E1), // Light cream
      secondaryGradientStart: const Color(0xFF01244C), // Dark blue
      secondaryGradientEnd: const Color(0xFF0B3459), // Darker blue
      // Default logo assets
      logoPath: 'assets/common/ksharks.png',
      logoTextPath: 'assets/images/logo/primary.svg',
      headerBgPath: 'assets/images/header/topheader.png',
      // Splash/Loading screen assets
      splashLogoPath: 'assets/defaultimages/commondefault_ksharks.png',
      splashBgPath: 'assets/common/splash.png',
      loadingBgPath: null, // Will use theme background color as fallback
    );
  }

  /// Generic default theme (uses WTLC theme)
  static ThemeConfig _defaultTheme() {
    return _wtlcTheme();
  }
}
