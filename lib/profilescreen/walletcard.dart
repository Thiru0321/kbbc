import "package:flutter/material.dart";
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wtlc/profilescreen/model.dart';
import 'package:wtlc/profilescreen/patronwallet.dart';

import '../app/constant/asset_images.dart';
import '../app/constant/colors.dart';
import '../app/constant/constant.dart';
import '../common/widget/svg_image.dart';

class PatronWalletData extends StatefulWidget {
  final String textvalue;
  final String label;

  const PatronWalletData({
    super.key,
    required this.textvalue,
    required this.label,
  });

  @override
  State<PatronWalletData> createState() => _PatronWalletDataState();
}

class _PatronWalletDataState extends State<PatronWalletData> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    ProfileItems item = const ProfileItems();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: PatronWallet(
        title: widget.label,
        title1: SizedBox(
          // color: Color.fromARGB(255, 142, 142, 142),
          height: 44.w,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w),
                child: svgPicture(
                  assetPath: ProfileImage.walletIcon,
                  color: ThemeColors.white,
                  height: 21.w,
                  width: 21.w,
                ),
              ),
              /*    const SizedBox(
                width: 14,
              ), */
              SizedBox(
                width: 5.w,
              ),
              Padding(
                padding: EdgeInsets.only(left: 0.w),
                child: Text(
                  widget.textvalue,
                  textScaler: const TextScaler.linear(1.0),
                  style: TextStyle(
                    fontFamily: Constant.fontFamily,
                    fontSize: item.fontsizes,
                    color: ThemeColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        // onTapPadding: 20.h,
        closedHeight: 44.w,
        scrollable: true,
        borderRadius: 10.w,
        openedHeight: 145.w,
      ),
    );
  }
}
