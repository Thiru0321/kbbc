import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wtlc/app/constant/colors.dart';
import 'package:pinput/pinput.dart';
import 'package:wtlc/app/utils/safe_pop.dart';

import '../app/constant/constant.dart';

// ignore: must_be_immutable
class EmailBottomSheet extends StatefulWidget {
  const EmailBottomSheet({
    super.key,
  });

  @override
  State<EmailBottomSheet> createState() => _EmailBottomSheetState();
}

class _EmailBottomSheetState extends State<EmailBottomSheet> {
  final String errorMessage = '';

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: const TextStyle(
          fontFamily: Constant.fontFamily,
          fontSize: 20,
          color: Color.fromRGBO(0, 0, 0, 1),
          fontWeight: FontWeight.w600),
      decoration: BoxDecoration(
        border: Border.all(color: ThemeColors.secondaryColor, width: 2),
        borderRadius: BorderRadius.circular(20),
      ),
    );

    return Padding(
      padding: EdgeInsets.only(left: 25.w, right: 25.w, top: 35.h),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const Icon(
            Icons.mail_outline,
            size: 56,
          ),
          SizedBox(
            height: 40.h,
          ),
          const Text(
            textScaler: TextScaler.linear(1.0),
            "We have sent you an email with a confirmation link. Please click the link to complete your registration",
            style: TextStyle(
              fontFamily: Constant.fontFamily,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(
            height: 10.h,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                child: Text(
                  'Ok',
                  textScaler: const TextScaler.linear(1.0),
                  style: TextStyle(
                    fontFamily: Constant.fontFamily,
                    fontSize: 12.sp,
                    color: ThemeColors.primaryColor,
                    decoration: TextDecoration.underline,
                  ),
                ),
                onPressed: () {
                  safePop(context);
                },
              ),
            ],
          )
        ],
      ),
    );
  }
}
