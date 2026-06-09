import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:flutter/material.dart';
import 'package:wtlc/profilescreen/model.dart';
import '../app/constant/asset_images.dart';
import '../app/constant/colors.dart';
import '../app/constant/constant.dart';
// import 'package:rxp2_comms/commonheader.dart';
import 'package:rxp2_common/rxcommon.dart';

import '../common/widget/svg_image.dart';

// ignore: must_be_immutable
class Prefrencesstatic extends StatefulWidget {
  const Prefrencesstatic({
    super.key,
  });

  @override
  State<Prefrencesstatic> createState() => _PrefrencesstaticState();
}

class _PrefrencesstaticState extends State<Prefrencesstatic> {
  bool isSwitched1 = false;
  bool isSwitched2 = false;
  bool isSwitched3 = false;
  bool isSwitched4 = false;

  var textValue = 'Switch is OFF';
  double? fonts;
  @override
  void initState() {
    super.initState();
    _getRecords();
  }

  Future<void> _getRecords() async {
    var res = await Common.userInfoTable.getUserInfoData();

    // ignore: unnecessary_null_comparison
    if (res != null && res.isNotEmpty) {
      setState(() {
        isSwitched1 = res.first.sMSOptInOutStatus.toString().contains('IN');
        isSwitched2 = res.first.emailOptInOutStatus.toString().contains('IN');
        isSwitched3 =
            res.first.gamingSMSOptInOutStatus.toString().contains('IN');
        isSwitched4 =
            res.first.gamingEmailOptInOutStatus.toString().contains('IN');
        // Common.setPreferenceBool('isSwitched1', isSwitched1);
        // Common.setPreferenceBool('isSwitched2', isSwitched2);
        // Common.setPreferenceBool('isSwitched3', isSwitched3);
        // Common.setPreferenceBool('isSwitched4', isSwitched4);
      });
    } else {
      setState(() {
        isSwitched1 = false;
        isSwitched2 = false;
        isSwitched3 = false;
        isSwitched4 = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ProfileItems item = const ProfileItems();
    // ignore: unused_local_variable
    final height = MediaQuery.of(context).size.height;

    return FutureBuilder<void>(
        future: _getRecords(),
        builder: (context, snapshot) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 3.5.h),
            child: Container(
              clipBehavior: Clip.antiAliasWithSaveLayer,
              decoration: BoxDecoration(
                  color: ThemeColors.white,
                  borderRadius: BorderRadius.all(
                    Radius.circular(12.r),
                  ),
                  boxShadow: const [
                    BoxShadow(
                        color: Color.fromARGB(50, 0, 0, 0),
                        offset: Offset(0, 2),
                        blurRadius: 8),
                  ]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width / (1.9),
                        height: 34.w,
                        decoration: BoxDecoration(
                          color: ThemeColors.secondaryColor,
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(0),
                            bottomRight: Radius.circular(15.0),
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 7.w, vertical: 5.h),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Align(
                                alignment: Alignment.center,
                                child: svgPicture(
                                  assetPath: ProfileImage.preference,
                                  color: ThemeColors.black,
                                  height: 19.w,
                                  width: 19.w,
                                ),
                              ),
                              SizedBox(
                                width: 12.w,
                              ),
                              Center(
                                child: Text(
                                  "PREFERENCES",
                                  textScaler: const TextScaler.linear(1.0),
                                  style: TextStyle(
                                    fontFamily: Constant.fontFamily,
                                    fontSize: item.fontsizes,
                                    color: ThemeColors.textColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 8.w,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
                    child: Column(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Promotional",
                              textScaler: const TextScaler.linear(1.0),
                              textAlign: TextAlign.start,
                              style: TextStyle(
                                fontFamily: Constant.fontFamily,
                                fontSize: 11.sp,
                                color: ThemeColors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      "SMS",
                                      textScaler: const TextScaler.linear(1.0),
                                      textAlign: TextAlign.start,
                                      style: TextStyle(
                                          fontFamily: Constant.fontFamily,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12.sp,
                                          color: ThemeColors.black),
                                    ),
                                    Container(
                                      margin:
                                          EdgeInsets.symmetric(horizontal: 5.w),
                                      child: Text(
                                        "-",
                                        textScaler:
                                            const TextScaler.linear(1.0),
                                        textAlign: TextAlign.start,
                                        style: TextStyle(
                                            fontFamily: Constant.fontFamily,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w800,
                                            color: ThemeColors.black),
                                      ),
                                    ),
                                    Text(
                                      isSwitched1 ? "ON" : "OFF",
                                      textScaler: const TextScaler.linear(1.0),
                                      textAlign: TextAlign.start,
                                      style: TextStyle(
                                          fontFamily: Constant.fontFamily,
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: ThemeColors.black),
                                    ),
                                  ],
                                ),
                                Container(
                                  margin: EdgeInsets.symmetric(
                                      horizontal: 25.w, vertical: 0),
                                  child: Text(
                                    "|",
                                    textScaler: const TextScaler.linear(1.0),
                                    textAlign: TextAlign.start,
                                    style: TextStyle(
                                        fontFamily: Constant.fontFamily,
                                        fontSize: 17.sp,
                                        fontWeight: FontWeight.w600,
                                        color: ThemeColors.primaryColor),
                                  ),
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      "EMAIL",
                                      textScaler: const TextScaler.linear(1.0),
                                      textAlign: TextAlign.start,
                                      style: TextStyle(
                                          fontFamily: Constant.fontFamily,
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: ThemeColors.black),
                                    ),
                                    Container(
                                      margin:
                                          EdgeInsets.symmetric(horizontal: 5.w),
                                      child: Text(
                                        "-",
                                        textScaler:
                                            const TextScaler.linear(1.0),
                                        textAlign: TextAlign.start,
                                        style: TextStyle(
                                            fontFamily: Constant.fontFamily,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w800,
                                            color: ThemeColors.black),
                                      ),
                                    ),
                                    Text(
                                      isSwitched2 ? "ON" : "OFF",
                                      textScaler: const TextScaler.linear(1.0),
                                      textAlign: TextAlign.start,
                                      style: TextStyle(
                                          fontFamily: Constant.fontFamily,
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: ThemeColors.black),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 0.w,
                            ),
                          ],
                        ),
                        // Column(
                        //   crossAxisAlignment: CrossAxisAlignment.start,
                        //   children: [
                        //     Text(
                        //       "Promotional",
                        //       textScaler: const TextScaler.linear(1.0),
                        //       textAlign: TextAlign.start,
                        //       style: TextStyle(
                        //         fontFamily: Constant.fontFamily,
                        //         fontSize: item.fontsizes,
                        //         color: ThemeColors.black,
                        //         fontWeight: FontWeight.bold,
                        //       ),
                        //     ),
                        //     SizedBox(height: 8.h),
                        //     Row(
                        //       mainAxisAlignment: MainAxisAlignment.start,
                        //       crossAxisAlignment: CrossAxisAlignment.center,
                        //       children: [
                        //         Row(
                        //           children: [
                        //             Text(
                        //               "SMS",
                        //               textScaler: const TextScaler.linear(1.0),
                        //               textAlign: TextAlign.start,
                        //               style: TextStyle(
                        //                   fontFamily: Constant.fontFamily,
                        //                   fontWeight: FontWeight.w600,
                        //                   fontSize: 12.sp,
                        //                   color: ThemeColors.black),
                        //             ),
                        //             Container(
                        //               margin:
                        //                   EdgeInsets.symmetric(horizontal: 5.w),
                        //               child: Text(
                        //                 "-",
                        //                 textScaler:
                        //                     const TextScaler.linear(1.0),
                        //                 textAlign: TextAlign.start,
                        //                 style: TextStyle(
                        //                     fontFamily: Constant.fontFamily,
                        //                     fontSize: 12.sp,
                        //                     fontWeight: FontWeight.w800,
                        //                     color: ThemeColors.black),
                        //               ),
                        //             ),
                        //             Text(
                        //               isSwitched1 ? "ON" : "OFF",
                        //               textScaler: const TextScaler.linear(1.0),
                        //               textAlign: TextAlign.start,
                        //               style: TextStyle(
                        //                   fontFamily: Constant.fontFamily,
                        //                   fontSize: 12.sp,
                        //                   fontWeight: FontWeight.w600,
                        //                   color: ThemeColors.black),
                        //             ),
                        //           ],
                        //         ),
                        //         Container(
                        //           margin: EdgeInsets.symmetric(
                        //               horizontal: 25.w, vertical: 0),
                        //           child: Text(
                        //             "|",
                        //             textScaler: const TextScaler.linear(1.0),
                        //             textAlign: TextAlign.start,
                        //             style: TextStyle(
                        //                 fontFamily: Constant.fontFamily,
                        //                 fontSize: 17.sp,
                        //                 fontWeight: FontWeight.w600,
                        //                 color: Color.fromARGB(149, 0, 0, 0)),
                        //           ),
                        //         ),
                        //         Row(
                        //           mainAxisAlignment:
                        //               MainAxisAlignment.spaceBetween,
                        //           crossAxisAlignment: CrossAxisAlignment.center,
                        //           children: [
                        //             Text(
                        //               "EMAIL",
                        //               textScaler: const TextScaler.linear(1.0),
                        //               textAlign: TextAlign.start,
                        //               style: TextStyle(
                        //                   fontFamily: Constant.fontFamily,
                        //                   fontSize: 12.sp,
                        //                   fontWeight: FontWeight.w600,
                        //                   color: ThemeColors.black),
                        //             ),
                        //             Container(
                        //               margin:
                        //                   EdgeInsets.symmetric(horizontal: 5.w),
                        //               child: Text(
                        //                 "-",
                        //                 textScaler:
                        //                     const TextScaler.linear(1.0),
                        //                 textAlign: TextAlign.start,
                        //                 style: TextStyle(
                        //                     fontFamily: Constant.fontFamily,
                        //                     fontSize: 12.sp,
                        //                     fontWeight: FontWeight.w800,
                        //                     color: ThemeColors.black),
                        //               ),
                        //             ),
                        //             Text(
                        //               isSwitched2 ? "ON" : "OFF",
                        //               textScaler: const TextScaler.linear(1.0),
                        //               textAlign: TextAlign.start,
                        //               style: TextStyle(
                        //                   fontFamily: Constant.fontFamily,
                        //                   fontSize: 12.sp,
                        //                   fontWeight: FontWeight.w600,
                        //                   color: ThemeColors.black),
                        //             ),
                        //           ],
                        //         ),
                        //       ],
                        //     ),
                        //     SizedBox(
                        //       height: 0.w,
                        //     ),
                        //   ],
                        // ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        });
  }
}
