import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kbbc/app/constant/asset_images.dart';
import 'package:kbbc/app/constant/colors.dart';
import 'package:kbbc/popup/popup.dart';
import 'package:rxp2_common/rxcommon.dart';
// import 'package:rxp2_comms/commonheader.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app_imports.dart';
import '../../../../common/widget/svg_image.dart';
import '../../../constant/constant.dart';
import '../../common/widgets/textfield.dart';

/// CREATED BY: SIVAKUMAR CHIDAMBARAM
/// DATE: 30-MAY-2023 10.50 AM IST
/// PURPOSE: MY VENUE
/// REMARKS: LOCATION
/// VERSION: 1.0.0+6

class MyVenue extends StatefulWidget {
  const MyVenue({super.key});

  @override
  State<MyVenue> createState() => _MyVenueState();
}

class _MyVenueState extends State<MyVenue> {
  String systemName = '';
  String location = '';
  String locationURL = '';

  Future<void> fetchDeviceData() async {
    try {
      final userInfoData =
          await Common.subsystemTable.getSubSystemData(Constant.systemID);
      debugPrint('UserInfoData: $userInfoData');

      if (userInfoData.isNotEmpty &&
          userInfoData.first.systemName != null &&
          userInfoData.first.location != null) {
        setState(() {
          systemName = userInfoData.first.systemName!.toString();
          location = userInfoData.first.location!.toString();
          locationURL = userInfoData.first.locationURL!.toString() == ""
              ? 'https://maps.app.goo.gl/HJgBWRnUi82QARBQ6'
              : userInfoData.first.locationURL!.toString();
        });
      } else {
        setState(() {
          systemName = 'Sharks at Kareela'.toUpperCase();
          location = '1 Bates Dr, Kareela Nsw 2232, Australia.';
          locationURL = 'https://maps.app.goo.gl/HJgBWRnUi82QARBQ6';
        });
      }
    } catch (e) {
      debugPrint('Error fetching device data: $e');
      setState(() {
        systemName = 'Sharks at Kareela'.toUpperCase();
        location = '1 Bates Dr, Kareela Nsw 2232, Australia.';
        locationURL = 'https://maps.app.goo.gl/HJgBWRnUi82QARBQ6';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchDeviceData();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> onTap() async {
    String errorMessage = await Common.messageTable.getMessagesByCode('100');

    if (await RXCommon.isInternetConnected() == false) {
      if (!mounted) return;
      PopUpWidgets.iosStylePopup(
          context, await RXP2AppSpecific.getSystemName(), errorMessage);
    } else {
      if (locationURL.isNotEmpty) {
        // final input = locationURL.toString();
        if (await canLaunchUrl(Uri.parse(locationURL))) {
          await launchUrl(Uri.parse(locationURL),
              mode: LaunchMode.inAppBrowserView);
        }
        // await launchUrl(Uri.parse(input));
      }
      /*  PersistentNavBarNavigator.pushNewScreen(
        context,
        screen: WebView(
          clickevent: locationURL.toString(),
          input: "",
          title: systemName,
          itemType: '',
          transId: '',
        ),

        withNavBar: false, // OPTIONAL VALUE. True by default.
      ); */
    }
  }

  DateTime? _lastTapTime;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Align(
        alignment: Alignment.centerLeft,
        child: Padding(
            padding: const EdgeInsets.only(
              left: 16, // Consistent 16px padding
              bottom: 10,
              right: 16,
            ), //apply padding to all four sides
            child: homeWidgettitle(context, 'MY VENUE')),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: 16), // Consistent 16px padding
        child: Container(
          height: 80.w,
          width: double.infinity,
          decoration: const BoxDecoration(
              color: ThemeColors.white,
              borderRadius: BorderRadius.all(Radius.circular(8))),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(left: 15.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 200.w,
                      child: Text(
                        systemName.toUpperCase(),
                        textScaler: const TextScaler.linear(1.0),
                        textAlign: TextAlign.start,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: Constant.fontFamily,
                          fontSize: 12.sp,
                          color: ThemeColors.textColor,
                          fontWeight: FontWeight.w600,
                        ),
                        softWrap: false,
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    SizedBox(
                      width: 160.w,
                      child: Text(
                        location,
                        textScaler: const TextScaler.linear(1.0),
                        textAlign: TextAlign.start,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: Constant.fontFamily,
                          fontSize: 10.sp,
                          color: ThemeColors.textColor,
                          fontWeight: FontWeight.w500,
                        ),
                        softWrap: false,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () async {
                  final now = DateTime.now();
                  if (_lastTapTime == null ||
                      now.difference(_lastTapTime!) >
                          const Duration(seconds: 1)) {
                    _lastTapTime = now;
                    await onTap();
                  }
                },
                child: Container(
                  height: 78.h,
                  width: 75.w,
                  decoration: BoxDecoration(
                      boxShadow: const [
                        BoxShadow(
                          blurRadius: 10.0,
                          color: Color.fromARGB(17, 0, 14, 22),
                          offset: Offset(-5.0, 0),
                        ),
                      ],
                      color: ThemeColors.secondaryColor,
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(0),
                          topRight: Radius.circular(8),
                          bottomLeft: Radius.circular(0),
                          bottomRight: Radius.circular(8))),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      svgPicture(
                        assetPath: HomeImages.map,
                        color: ThemeColors.primaryColor,
                        height: 25.w,
                        width: 25.w,
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: 3.w),
                        child: const Text(
                          'VIEW MAP',
                          textScaler: TextScaler.linear(1.0),
                          style: TextStyle(
                              fontFamily: Constant.fontFamily,
                              color: ThemeColors.textColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w700),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      )
    ]);
  }
}
