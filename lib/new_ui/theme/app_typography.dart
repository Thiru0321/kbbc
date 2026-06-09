import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'theme_service.dart';

/// Typography styles for the new UI.
/// Now uses dynamic colors from ThemeService.
/// Font is bundled in assets/fonts for offline use.
class AppTypography {
  AppTypography._();

  // Font Family - uses bundled font from assets/fonts
  // NunitoSans is the default, bundled in the app
  static String get fontFamily => ThemeService.isInitialized
      ? ThemeService.current.fontFamily
      : 'NunitoSans';

  // ============================================
  // Section Title (Home page sections like "My Rewards")
  // 20px, theme text primary color (black for light, white for dark)
  // Bold (700) for consistency with all titles
  // ============================================
  static TextStyle get sectionTitle => TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontVariations: const [FontVariation('wght', 700)],
        color: AppColors.textPrimary,
      );

  // ============================================
  // Card Typography
  // ============================================
  // Card Title - 18px bold (700)
  static TextStyle get cardTitle => TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontVariations: const [FontVariation('wght', 700)],
        color: AppColors.textPrimary,
      );

  // Card Subtitle/Secondary Text - 16px medium (500)
  static TextStyle get cardSubtitle => TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontVariations: const [FontVariation('wght', 500)],
        color: AppColors.textSecondary,
      );

  // Display Styles (Large headers) - Bold (700)
  static TextStyle get displayLarge => TextStyle(
        fontFamily: fontFamily,
        fontSize: 32,
        fontVariations: const [FontVariation('wght', 700)],
        color: AppColors.textPrimary,
        letterSpacing: -0.5,
      );

  static TextStyle get displayMedium => TextStyle(
        fontFamily: fontFamily,
        fontSize: 28,
        fontVariations: const [FontVariation('wght', 700)],
        color: AppColors.textPrimary,
        letterSpacing: -0.25,
      );

  static TextStyle get displaySmall => TextStyle(
        fontFamily: fontFamily,
        fontSize: 24,
        fontVariations: const [FontVariation('wght', 700)],
        color: AppColors.textPrimary,
      );

  // Headline Styles (Section headers) - Bold (700)
  static TextStyle get headlineLarge => TextStyle(
        fontFamily: fontFamily,
        fontSize: 22,
        fontVariations: const [FontVariation('wght', 700)],
        color: AppColors.textPrimary,
      );

  static TextStyle get headlineMedium => TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontVariations: const [FontVariation('wght', 700)],
        color: AppColors.textPrimary,
      );

  static TextStyle get headlineSmall => TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontVariations: const [FontVariation('wght', 700)],
        color: AppColors.textPrimary,
      );

  // Title Styles (Card titles, list items)
  static TextStyle get titleLarge => TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontVariations: const [FontVariation('wght', 700)],
        color: AppColors.textPrimary,
      );

  static TextStyle get titleMedium => TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontVariations: const [FontVariation('wght', 500)],
        color: AppColors.textPrimary,
      );

  static TextStyle get titleSmall => TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontVariations: const [FontVariation('wght', 500)],
        color: AppColors.textPrimary,
      );

  // Body Styles (Paragraphs, descriptions) - w500 for readable body text
  static TextStyle get bodyLarge => TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontVariations: const [FontVariation('wght', 500)],
        color: AppColors.textPrimary,
        height: 1.5,
      );

  static TextStyle get bodyMedium => TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontVariations: const [FontVariation('wght', 500)],
        color: AppColors.textPrimary,
        height: 1.5,
      );

  static TextStyle get bodySmall => TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        fontVariations: const [FontVariation('wght', 500)],
        color: AppColors.textSecondary,
        height: 1.4,
      );

  // Label Styles (Buttons, chips, badges) - Bold (700)
  static TextStyle get labelLarge => TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontVariations: const [FontVariation('wght', 700)],
        color: AppColors.textPrimary,
        letterSpacing: 0.5,
      );

  static TextStyle get labelMedium => TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        fontVariations: const [FontVariation('wght', 500)],
        color: AppColors.textPrimary,
        letterSpacing: 0.5,
      );

  static TextStyle get labelSmall => TextStyle(
        fontFamily: fontFamily,
        fontSize: 10,
        fontVariations: const [FontVariation('wght', 500)],
        color: AppColors.textSecondary,
        letterSpacing: 0.5,
      );

  // Special Styles
  static TextStyle get caption => TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        fontVariations: const [FontVariation('wght', 500)],
        color: AppColors.textTertiary,
      );

  static TextStyle get overline => TextStyle(
        fontFamily: fontFamily,
        fontSize: 10,
        fontVariations: const [FontVariation('wght', 500)],
        color: AppColors.textTertiary,
        letterSpacing: 1.5,
      );

  static TextStyle get button => TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontVariations: const [FontVariation('wght', 700)],
        letterSpacing: 0.5,
      );

  // Navigation
  static TextStyle get navLabel => TextStyle(
        fontFamily: fontFamily,
        fontSize: 10,
        fontVariations: const [FontVariation('wght', 500)],
        letterSpacing: 0.3,
      );

  static TextStyle get navLabelActive => TextStyle(
        fontFamily: fontFamily,
        fontSize: 10,
        fontVariations: const [FontVariation('wght', 700)],
        color: AppColors.primary,
        letterSpacing: 0.3,
      );
}
