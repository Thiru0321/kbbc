import 'package:flutter/material.dart';

import '../../../constant/colors.dart';
import '../../../constant/custom_text_style.dart';

AppBar appbarSmall(BuildContext context, String title) {
  return AppBar(
    surfaceTintColor: Colors.transparent,
    centerTitle: true,
    automaticallyImplyLeading: false,
    title: Text(
        textScaler: const TextScaler.linear(1.0),
        title,
        style: CustomTextStyle.getAppBarTitleStyle(Colors.white)),
    leading: InkWell(
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      onTap: () {
        // if (title == Strings.titleMore)
        //   BlocProvider.of<NavigationCubit>(context)
        //       .getNavBarItem(NavbarItem.home);
        // else
        Navigator.pop(context);
      },
      child: const Icon(
        Icons.arrow_back_ios,
        color: ThemeColors.white,
        size: 25, // add custom icons also
      ),
    ),
    backgroundColor: ThemeColors.primaryColor,
    shadowColor: Colors.transparent,
  );
}
