import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kbbc/app/utils/safe_pop.dart';
import '../app/constant/colors.dart';
import '../app/constant/constant.dart';

class PassCodePopUp {
  /// CREATED BY: SIVAKUMAR CHIDAMBARAM
  /// DATE: 17-JUL-2023 08.00 AM IST
  /// PURPOSE:
  /// REMARKS:
  /// VERSION: 1.0.0+12

  static Future<void> enterPin(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierColor: ThemeColors.popupBackgroundColor,
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(left: 15.w, right: 15.w),
          // ignore: avoid_unnecessary_containers
          child: Container(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: () {
                    safePop(context);
                  },
                  child: Icon(Icons.close, size: 23.w, color: Colors.white),
                ),
                const SizedBox(
                  height: 8,
                ),
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(25),
                    bottomLeft: Radius.circular(25),
                    bottomRight: Radius.circular(25),
                  ),
                  child: ClipRect(
                      child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 35.0, sigmaY: 35.0),
                    child: Container(
                        // height: 420,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(193, 87, 87, 87)
                              .withValues(alpha: 0.3),
                          border: Border.all(
                              color:
                                  ThemeColors.primaryColor, // Set border color
                              width: 3.0),
                          borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(25),
                              bottomLeft: Radius.circular(25),
                              bottomRight: Radius.circular(25)), //here
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(top: 15.w, bottom: 40.w),
                              child: Text(
                                'ENTER YOUR PIN',
                                textScaler: const TextScaler.linear(1.0),
                                style: TextStyle(
                                    fontFamily: Constant.fontFamily,
                                    fontSize: 18.sp,
                                    decoration: TextDecoration.none,
                                    fontWeight: FontWeight.w700,
                                    color: const Color.fromARGB(
                                        255, 255, 255, 255)),
                              ),
                            ),
                            Expanded(
                              child: TextField(
                                // controller: emailController,
                                keyboardType: TextInputType.emailAddress,
                                cursorColor: ThemeColors.secondaryColor,
                                style: TextStyle(
                                    fontFamily: Constant.fontFamily,
                                    color: ThemeColors.secondaryColor,
                                    fontSize: 12.sp),
                                decoration: InputDecoration(
                                  hintText: "Enter your email address",
                                  contentPadding: const EdgeInsets.all(0),
                                  hintStyle: const TextStyle(
                                      fontFamily: Constant.fontFamily,
                                      color: Colors.black), //<-- SEE HERE
                                  labelStyle: const TextStyle(
                                      fontFamily: Constant.fontFamily,
                                      color: Colors.black),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                      borderSide: BorderSide.none,
                                      borderRadius:
                                          BorderRadius.circular(50.r)),
                                ),
                                onChanged: (val) {
                                  // email = val;
                                },
                              ),
                            ),
                          ],
                        )),
                  )),
                ),
                SizedBox(
                  height: 23.w,
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
