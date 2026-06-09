import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

Widget svgPicture({
  required String assetPath,
  Color? color,
  double height = 24,
  double width = 24,
  BoxFit? fit,
}) {
  if (fit != null) {
    return SvgPicture.asset(
      assetPath,
      height: height,
      width: width,
      fit: fit,
      colorFilter:
          color != null ? ColorFilter.mode(color, BlendMode.srcIn) : null,
    );
  } else {
    return SvgPicture.asset(
      assetPath,
      height: height,
      width: width,
      colorFilter:
          color != null ? ColorFilter.mode(color, BlendMode.srcIn) : null,
    );
  }
}
