import 'package:flutter/material.dart';

import '../../../constant/asset_images.dart';
import '../../../constant/colors.dart';
import '../../../constant/constant.dart';
import '../../../constant/custom_text_style.dart';

AppBar appbarLarge(BuildContext context, String title, String imagename) {
  double screenheight = MediaQuery.of(context).size.height / 4;

  return AppBar(
    surfaceTintColor: Colors.transparent,
    toolbarHeight: screenheight, //Constant.imageheader,
    automaticallyImplyLeading: false,
    // centerTitle: true,
    title: Container(
        height: screenheight, //Constant.imageheader,
        margin: const EdgeInsets.only(top: Constant.padding20),
        child: Align(
          alignment: Alignment.topCenter,
          child: Row(
            children: <Widget>[
              IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                // BlocProvider.of<NavigationCubit>(context)
                //     .getNavBarItem(NavbarItem.home),
                // icon: Icon(Icons.arrow_back_ios, color: Colors.white),
              ),
              Expanded(
                child: Text(
                  title,
                  textScaler: const TextScaler.linear(1.0),
                  textAlign: TextAlign.center,
                  style: CustomTextStyle.getAppBarTitleStyle(Colors.white),
                ),
              ),
              // Your widgets here
            ],
          ),
        )),
    flexibleSpace: Container(
      // height: Constant.imageheader,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(AppImages.assetImage + imagename),
          fit: BoxFit.fill,
        ),
        shape: BoxShape.rectangle,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(Constant.cornerRadius20),
        ),
      ),
    ),
    backgroundColor: ThemeColors.primaryColor,
  );
}
