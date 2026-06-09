import 'package:flutter/material.dart';
import 'package:kbbc/new_ui/theme/app_colors.dart';

class ThemeColors {
  // Use theme-aware primary color (now dark blue)
  static Color get secondaryColor => AppColors.primary; // Dark Blue from theme
  static String hexValue = '0x00FFFFFF'.substring(4);
  static String hexColor1 = '0xFF0B3459'.substring(4); // Dark Blue
  static String hexColor2 = '0xFF0B3459'.substring(4); // Dark Blue

  static const Color white = Colors.white; //White
  // Use theme primary color (dark blue) for buttons
  static Color get primaryColor => AppColors.primary;
  static const tierColor = Color(0xFF58595B);

  static const accent = Color(0xFF414141);
  static const popupBackgroundColor = Color.fromARGB(94, 0, 0, 0);
  static const footerBackgroundColor = Color(0xFF4D575C);
  static const navigationBackgroundColor = Colors.transparent;

  static const Color black = Colors.black;
  static const Color grey = Colors.grey;
  static const Color shimmerlayoutbasecolor = Color.fromARGB(23, 0, 0, 0);
  static Color shimmerlayouthighlightcolor = const Color.fromARGB(79, 0, 0, 0);

  static const Color shimmerbasecolor = Color.fromARGB(23, 0, 0, 0);
  static Color shimmerhighlightcolor = const Color.fromARGB(79, 0, 0, 0);
  static const Color footerActiveColor = Color(0xFF000000);
  static const Color footerInActiveColor = Color(0xFF0082BA);

  //created by Thiru 14jun2024
  static const textColor = Color(0xFF000000);
  static Color get borderColor => secondaryColor; // Use dark blue border
}
