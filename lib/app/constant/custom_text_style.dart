import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'constant.dart';

class CustomTextStyle {
  CustomTextStyle({required fontS});

  static TextStyle getAppBarTitleStyle(Color color) => TextStyle(
        fontFamily: Constant.fontFamily,
        color: color,
        fontVariations: const [FontVariation('wght', 700)],
        fontSize: 16,
      );
  static TextStyle getCompTitleStyle(Color color) {
    return TextStyle(
      fontFamily: Constant.fontFamily,
      color: color,
      fontVariations: const [FontVariation('wght', 700)],
      // fontSize: 10 + 2.sp,
    );
  }

  static TextStyle getsubTitleStyle(Color color) {
    return TextStyle(
      fontFamily: Constant.fontFamily,
      color: color,
      fontVariations: const [FontVariation('wght', 400)],
      fontSize: 12,
    );
  }

  static TextStyle getTitleStyle(Color color) {
    return TextStyle(
      fontFamily: Constant.fontFamily,
      color: color,
      fontVariations: const [FontVariation('wght', 700)],
      fontSize: 15,
    );
  }

  static TextStyle getInterestTagStyle(Color color) => TextStyle(
        fontFamily: Constant.fontFamily,
        color: color,
        fontVariations: const [FontVariation('wght', 400)],
        fontSize: 8,
      );

  static TextStyle getTextFieldStyle(Color color) => TextStyle(
        fontFamily: Constant.fontFamily,
        color: color,
        fontVariations: const [FontVariation('wght', 400)],
        fontSize: 14,
      );
  static TextStyle getDescStyle(Color color) {
    return TextStyle(
        fontFamily: Constant.fontFamily,
        color: color,
        fontSize: 9.5 + 2.sp, //item.memheader,
        fontVariations: const [FontVariation('wght', 400)],
        height: 1.25 //You can set your custom height here

        );
  }
}
