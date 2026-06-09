import "package:flutter/material.dart";
import 'package:wtlc/profilescreen/model.dart';
// ignore: unused_import
import 'package:wtlc/profilescreen/patronwallet.dart';
import 'package:wtlc/profilescreen/pointbalance.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../app/constant/asset_images.dart';
import '../app/constant/colors.dart';
import '../app/constant/constant.dart';
import '../common/widget/svg_image.dart';

class PointData extends StatefulWidget {
  final String textvalue;
  final String label;
  final bool showTotalPoints;
  final String totalPointsText;
  final bool enablePoints;
  final bool enableWallet;

  const PointData(
      {super.key,
      required this.textvalue,
      required this.label,
      required this.showTotalPoints,
      required this.totalPointsText,
      required this.enablePoints,
      required this.enableWallet});

  @override
  State<PointData> createState() => _PointDataState();
}

class _PointDataState extends State<PointData> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    ProfileItems item = const ProfileItems();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: PointBalance(
        totalPointsText: widget.totalPointsText,
        enablePoints: widget.enablePoints, enableWallet: widget.enableWallet,
        showTotalPoints: widget.showTotalPoints,
        title: widget.textvalue,
        title1: SizedBox(
          // color: Color.fromARGB(255, 142, 142, 142),
          height: 44.w,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: svgPicture(
                  assetPath: ProfileImage.walletIcon,
                  color: ThemeColors.black,
                  height: 26.w,
                  width: 21.w,
                ),
              ),
              SizedBox(
                width: 5.w,
              ),
              Padding(
                padding: EdgeInsets.only(left: 0.w),
                child: Text(
                  'SHOW MY ${widget.textvalue}',
                  textScaler: const TextScaler.linear(1.0),
                  style: TextStyle(
                    fontFamily: Constant.fontFamily,
                    fontSize: item.fontsizes,
                    color: ThemeColors.textColor,
                    fontVariations: const [FontVariation('wght', 700)],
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
        openedHeight: widget.enablePoints && widget.enableWallet
            ? 200.w
            : widget.enablePoints && !widget.enableWallet
                ? 125.w
                : 145.w,
      ),
    );
  }
}
