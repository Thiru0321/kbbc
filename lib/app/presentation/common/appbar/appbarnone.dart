import 'package:flutter/material.dart';
import '../../../../custom-widget-tabs.widget.dart';
import '../../../constant/colors.dart';
import '../../../constant/custom_text_style.dart';

AppBar appbarnone(BuildContext context, String title) {
  return AppBar(
    surfaceTintColor: Colors.transparent,
    centerTitle: true,
    automaticallyImplyLeading: false,
    title: Text(title,
        textScaler: const TextScaler.linear(1.0),
        style: CustomTextStyle.getAppBarTitleStyle(Colors.white)),
    leading: InkWell(
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      onTap: () {
        isMyRewards = false;

        // safePop(context);
        CustomWidgetExample.updateIndex(0);
        /*  PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: CustomWidgetExample(
            menuScreenContext: context,
            // dirPath: widget.dirPath,
            initIndex: 0,
          ),
          withNavBar: false, // OPTIONAL VALUE. True by default.
          
        ); */
      },
      child: const Icon(
        Icons.arrow_back_ios,
        color: ThemeColors.white,
      ),
    ),
    backgroundColor: ThemeColors.primaryColor,
    shadowColor: Colors.transparent,
  );
}
