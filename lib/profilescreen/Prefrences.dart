import 'package:kbbc/app_imports.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:kbbc/common/widget/custom_text.dart';
import 'package:kbbc/profilescreen/model.dart';
import '../app/constant/asset_images.dart';
import '../app/constant/colors.dart';
import '../common/widget/svg_image.dart';

class Prefrences extends StatefulWidget {
  const Prefrences({
    super.key,
    required this.emailOptIn,
    required this.smsOptIn,
  });
  final String emailOptIn;
  final String smsOptIn;

  @override
  _PrefrencesState createState() => _PrefrencesState();
}

class _PrefrencesState extends State<Prefrences> {
  bool? isSwitched2;
  bool? isSwitched1;
  bool? switch2;
  bool? switch1;
  final String textValue = 'Switch is OFF';

  double? fonts;

  @override
  void initState() {
    super.initState();
    getData();
    // Initialize isSwitched1 based on the initial value of smsOptIn
    isSwitched1 = widget.smsOptIn.toString().contains('IN');
    isSwitched2 = widget.emailOptIn.toString().contains('IN');
    if (isSwitched1!) {
      Common.setPreferenceBool('isSwitched1', isSwitched1!);
    }
    if (isSwitched2!) {
      Common.setPreferenceBool('isSwitched2', isSwitched2!);
    }
    setState(() {
      switch1 = isSwitched1;
      switch2 = isSwitched2;
      debugPrint(switch1.toString());
      debugPrint(switch2.toString());
    });
  }

  Future<void> getData() async {
    bool val1 = await Common.getPreferenceBool('isSwitched1');
    bool val2 = await Common.getPreferenceBool('isSwitched2');
    Common.setPreferenceBool('switch1', val1);
    Common.setPreferenceBool('switch2', val2);
    // setState(() {
    //   switch1 = val1;
    //   switch2 = val2;
    // });
  }

  @override
  Widget build(BuildContext context) {
    ProfileItems item = const ProfileItems();
    // ignore: unused_local_variable
    final height = MediaQuery.of(context).size.height;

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
                  height: 34.w,
                  decoration: BoxDecoration(
                    color: ThemeColors.secondaryColor,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(0),
                      bottomRight: Radius.circular(15.0),
                    ),
                  ),
                  child: Row(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 15.w),
                        child: Align(
                          alignment: Alignment.center,
                          child: svgPicture(
                            assetPath: ProfileImage.preference,
                            color: ThemeColors.black,
                            height: 18.h,
                            width: 18.h,
                          ),
                        ),
                      ),
                      Center(
                        child: CustomText(
                          text: "PREFERENCES",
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
              ],
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Promotional".toUpperCase(),
                    textScaler: const TextScaler.linear(1.0),
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontFamily: Constant.fontFamily,
                      fontSize: item.fontsizes,
                      color: ThemeColors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                          SizedBox(
                            width: 6.w,
                          ),
                          Opacity(
                            opacity: switch1 != null && switch1! ? 0.5 : 1.0,
                            child: FlutterSwitch(
                              activeText: 'ON',
                              inactiveText: 'OFF',
                              showOnOff: true,
                              valueFontSize: 10.sp,
                              activeTextFontWeight: FontWeight.w700,
                              inactiveTextFontWeight: FontWeight.w700,
                              toggleSize: 20.w,
                              padding: 1.5.w,
                              width: 51.w,
                              height: 23.w,
                              activeToggleColor: ThemeColors.primaryColor,
                              inactiveToggleColor: ThemeColors.primaryColor,
                              activeTextColor: ThemeColors.primaryColor,
                              inactiveTextColor: ThemeColors.primaryColor,
                              activeColor: ThemeColors.secondaryColor,
                              inactiveColor: ThemeColors.secondaryColor,
                              activeSwitchBorder: Border.all(
                                color: ThemeColors.white,
                                width: 1.r,
                              ),
                              value: isSwitched1!,
                              onToggle: (val1) async {
                                if (!switch1!) {
                                  setState(() {
                                    isSwitched1 = val1;
                                  });
                                }
                                Common.setPreferenceBool(
                                    'isSwitched1', isSwitched1!);
                              },
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            "EMAIL",
                            textScaler: const TextScaler.linear(1.0),
                            textAlign: TextAlign.start,
                            style: TextStyle(
                                fontFamily: Constant.fontFamily,
                                fontWeight: FontWeight.w600,
                                fontSize: 12.sp,
                                color: ThemeColors.black),
                          ),
                          SizedBox(
                            width: 6.w,
                          ),
                          Opacity(
                            opacity: switch2 != null && switch2! ? 0.5 : 1.0,
                            child: FlutterSwitch(
                              activeText: 'ON',
                              inactiveText: 'OFF',
                              showOnOff: true,
                              valueFontSize: 10.sp,
                              activeTextFontWeight: FontWeight.w700,
                              inactiveTextFontWeight: FontWeight.w700,
                              toggleSize: 20.w,
                              padding: 1.5.w,
                              width: 51.w,
                              height: 23.w,
                              activeToggleColor: ThemeColors.primaryColor,
                              inactiveToggleColor: ThemeColors.primaryColor,
                              activeTextColor: ThemeColors.primaryColor,
                              inactiveTextColor: ThemeColors.primaryColor,
                              activeColor: ThemeColors.secondaryColor,
                              inactiveColor: ThemeColors.secondaryColor,
                              activeSwitchBorder: Border.all(
                                color: ThemeColors.white,
                                width: 1.r,
                              ),
                              value: isSwitched2!,
                              onToggle: (val2) async {
                                if (!switch2!) {
                                  setState(() {
                                    isSwitched2 = val2;
                                  });
                                }
                                Common.setPreferenceBool(
                                    'isSwitched2', isSwitched2!);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 10.w,
                  ),
                  /*  Text(textScaler: const TextScaler.linear(1.0),
                    "Gaming Material",
                    textAlign: TextAlign.start,
                    style: TextStyle(
      fontFamily: Constant.fontFamily,
                      fontFamily: Constant.fontFamily,
                      fontSize: item.fontsizes,
                      color: ThemeColors.secondaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10.w),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Text(textScaler: const TextScaler.linear(1.0),
                            "SMS",
                            textAlign: TextAlign.start,
                            style: TextStyle(
      fontFamily: Constant.fontFamily,
                                fontSize: 10.sp,
                                color: ThemeColors.secondaryColor),
                          ),
                          SizedBox(
                            width: 6.w,
                          ),
                          FlutterSwitch(
                            activeText: 'ON',
                            inactiveText: 'OFF',
                            showOnOff: true,
                            valueFontSize: 10.sp,
                            activeTextFontWeight: FontWeight.w700,
                            inactiveTextFontWeight: FontWeight.w700,
                            // toggleSize: 40.h,
                            toggleSize: 20.w,
                            padding: 1.5.w,
                            width: 51.w,
                            height: 23.w,
                            activeToggleColor: ThemeColors.secondaryColor,
                            inactiveToggleColor: ThemeColors.secondaryColor,
                            activeTextColor: ThemeColors.secondaryColor,
                            inactiveTextColor: ThemeColors.secondaryColor,
                            activeColor: ThemeColors.primaryColor,
                            inactiveColor: ThemeColors.white,
                            value: isSwitched3,
                            switchBorder: Border.all(
                              color: ThemeColors.secondaryColor,
                              width: 1.r,
                            ),
                            onToggle: (val) async {
                              setState(() {
                              
                                isSwitched3 = val;
                              });
                               SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSwitched3', val);
  
                            },
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(textScaler: const TextScaler.linear(1.0),
                            "EMAIL",
                            textAlign: TextAlign.start,
                            style: TextStyle(
      fontFamily: Constant.fontFamily,
                                fontSize: 10.sp,
                                color: ThemeColors.secondaryColor),
                          ),
                          SizedBox(
                            width: 6.w,
                          ),
                          FlutterSwitch(
                            activeText: 'ON',
                            inactiveText: 'OFF',
                            showOnOff: true,
                            valueFontSize: 10.sp,
                            activeTextFontWeight: FontWeight.w700,
                            inactiveTextFontWeight: FontWeight.w700,
                            toggleSize: 20.w,
                            padding: 1.5.w,
                            width: 51.w,
                            height: 23.w,
                            activeToggleColor: ThemeColors.secondaryColor,
                            inactiveToggleColor: ThemeColors.secondaryColor,
                            activeTextColor: ThemeColors.secondaryColor,
                            inactiveTextColor: ThemeColors.secondaryColor,
                            activeColor: ThemeColors.primaryColor,
                            inactiveColor: ThemeColors.white,
                            value: isSwitched4,
                            switchBorder: Border.all(
                              color: ThemeColors.secondaryColor,
                              width: 1.r,
                            ),
                            onToggle: (val) async {
                              setState(() {
                                isSwitched4 = val;
                              });
                               SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSwitched4', val);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),*/
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
