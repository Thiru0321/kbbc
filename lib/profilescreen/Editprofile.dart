import 'package:kbbc/app_imports.dart';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:kbbc/command_call.dart';
import 'package:kbbc/common/widget/custom_text.dart';
import 'package:kbbc/profilescreen/constants.dart';
import 'package:kbbc/profilescreen/prefrences.dart';
import '../app/constant/asset_images.dart';
import '../common/widget/svg_image.dart';
import '../screens/loadingscreen.dart';

class CustomDialogBox extends StatefulWidget {
  const CustomDialogBox({
    super.key,
    required this.phno,
    required this.mailid,
    required this.emailOptIn,
    required this.smsOptIn,
    required this.marketingOptIn,
    required this.gamingEmailOptIn,
    required this.gamingSMSOptIn,
  });

  final String phno;
  final String mailid;
  final String emailOptIn;
  final String smsOptIn;
  final String marketingOptIn;
  final String gamingEmailOptIn;
  final String gamingSMSOptIn;

  @override
  _CustomDialogBoxState createState() => _CustomDialogBoxState();
}

class _CustomDialogBoxState extends State<CustomDialogBox> {
  String email = '';
  String mobile = '';

  late TextEditingController mobileController;
  late TextEditingController emailController;

  @override
  void initState() {
    super.initState();
    String mail = RXP2AppSpecific.checkInput(widget.mailid.toString());
    String emailId = Uri.decodeComponent(mail);
    mobileController = TextEditingController(
        text: widget.phno.isEmpty ? "04" : widget.phno.toString());
    emailController =
        TextEditingController(text: widget.mailid.isEmpty ? '' : emailId);
  }

  final FocusNode _nodeText = FocusNode();

  KeyboardActionsConfig _buildConfig(BuildContext context) {
    return KeyboardActionsConfig(
        keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
        keyboardBarColor: Colors.grey[200],
        nextFocus: true,
        actions: [
          KeyboardActionsItem(
            displayArrows: false,
            focusNode: _nodeText,
            displayDoneButton: true,
          ),
        ]);
  }

  @override
  void dispose() {
    // Don't forget to dispose the TextEditingController
    mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Dialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Constants.padding),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: contentBox(context),
        ),
      ),
    );
  }

  GestureDetector contentBox(context) {
    final width = MediaQuery.of(context).size.width;
    final mediaQueryData = MediaQuery.of(context);
    return GestureDetector(
      onTap: () {
        // FocusScope.of(context).unfocus(); // Alternative approach
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: MediaQuery(
          // Set the default textScaleFactor to 1.0 for
          // the whole subtree.
          data:
              mediaQueryData.copyWith(textScaler: const TextScaler.linear(1.0)),
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Container(
              margin: EdgeInsets.only(bottom: 25.w),
              alignment: Alignment.center,
              child: Stack(
                children: [
                  Padding(
                      padding: const EdgeInsets.only(top: 54),
                      child: ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(25),
                            bottomLeft: Radius.circular(25),
                            bottomRight: Radius.circular(25),
                          ),
                          child: ClipRect(
                              child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                      sigmaX: 35.0, sigmaY: 35.0),
                                  child: Container(
                                    padding: EdgeInsets.only(
                                        left: 15.w, top: 50.w, right: 15.w),
                                    // margin: EdgeInsets.only(top: 12.w),
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: ThemeColors.secondaryColor
                                          .withValues(alpha: 0.05),
                                      border: Border.all(
                                        color: ThemeColors.secondaryColor,
                                        width: 3.0,
                                      ),
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(25),
                                        bottomLeft: Radius.circular(25),
                                        bottomRight: Radius.circular(25),
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        SizedBox(
                                          height: 10.w,
                                        ),
                                        CustomText(
                                          text: Constants.heading,
                                          style: TextStyle(
                                              fontFamily: Constant.fontFamily,
                                              color: ThemeColors.white,
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.w700),
                                        ),
                                        SizedBox(
                                          height: 10.w,
                                        ),
                                        Center(
                                          child: Container(
                                            height: 38.w,
                                            width: width,
                                            decoration: BoxDecoration(
                                              color: ThemeColors.white,
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(30.r)),
                                              boxShadow: const [
                                                BoxShadow(
                                                    offset: Offset(0.0, 3.0),
                                                    blurRadius: 6,
                                                    color: Color.fromARGB(
                                                        34, 0, 0, 0),
                                                    spreadRadius: 2)
                                              ],
                                              //   topLeft: Radius.circular(40.0),
                                              // bottomLeft: Radius.circular(40.0),
                                            ),
                                            child: Row(
                                              children: [
                                                Padding(
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 15.w),
                                                  child: Align(
                                                    alignment: Alignment.center,
                                                    child: svgPicture(
                                                      assetPath: ProfileImage
                                                          .mobileEdit,
                                                      color: ThemeColors
                                                          .primaryColor,
                                                      height: 18.h,
                                                      width: 18.h,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                    child: KeyboardActions(
                                                  disableScroll: true,
                                                  config: _buildConfig(context),
                                                  child: TextField(
                                                    focusNode: _nodeText,
                                                    maxLength: 10,
                                                    controller:
                                                        mobileController,
                                                    keyboardType:
                                                        TextInputType.number,
                                                    cursorColor: ThemeColors
                                                        .primaryColor,
                                                    style: TextStyle(
                                                      fontFamily:
                                                          Constant.fontFamily,
                                                      color: ThemeColors
                                                          .primaryColor,
                                                      fontSize: 13.sp,
                                                    ),
                                                    inputFormatters: <TextInputFormatter>[
                                                      FilteringTextInputFormatter
                                                          .digitsOnly,
                                                    ],
                                                    decoration: InputDecoration(
                                                      counterText: '',
                                                      filled: true,
                                                      hintText:
                                                          "Enter your Mobile Number",
                                                      contentPadding:
                                                          const EdgeInsets.all(
                                                              0),
                                                      hintStyle: TextStyle(
                                                        fontFamily:
                                                            Constant.fontFamily,
                                                        color: ThemeColors
                                                            .primaryColor,
                                                      ),
                                                      labelStyle:
                                                          const TextStyle(
                                                        fontFamily:
                                                            Constant.fontFamily,
                                                        color: Colors.black,
                                                      ),
                                                      fillColor:
                                                          ThemeColors.white,
                                                      border:
                                                          OutlineInputBorder(
                                                        borderSide:
                                                            BorderSide.none,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(50.r),
                                                      ),
                                                    ),
                                                    onChanged: (value) {
                                                      setState(() {
                                                        if (value
                                                            .startsWith('04')) {
                                                          mobile =
                                                              value; // Allow changes if the input already starts with '04'
                                                        } else if (value
                                                                .startsWith(
                                                                    '0') &&
                                                            value.length == 1) {
                                                          // If the input is only '0', reset to the default '04'
                                                          mobile = '04';
                                                        } else if (value
                                                            .startsWith('0')) {
                                                          // If the input starts with '0', replace '0' with '04'
                                                          mobile = '04';
                                                        } else {
                                                          // Enforce '04' prefix by concatenating it with the remaining digits
                                                          mobile = '04';
                                                        }

                                                        // Limit the total length to 12 characters (including '04')
                                                        if (mobile.length >
                                                            12) {
                                                          mobile = mobile
                                                              .substring(0, 12);
                                                        }

                                                        // Update the text in the controller to reflect changes
                                                        mobileController.value =
                                                            TextEditingValue(
                                                          text: mobile,
                                                          selection: TextSelection
                                                              .collapsed(
                                                                  offset: mobile
                                                                      .length),
                                                        );
                                                        /*   mobileController.value =
                                                            TextEditingValue(
                                                                text: value,
                                                                selection:
                                                                    TextSelection
                                                                        .collapsed(
                                                                  offset: value
                                                                          .startsWith(
                                                                              '04')
                                                                      ? value
                                                                          .length
                                                                      : 2,
                                                                )); */
                                                      });
                                                    },
                                                  ),
                                                )),
                                              ],
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: 10.w,
                                        ),
                                        Center(
                                          child: Container(
                                            height: 38.w,
                                            width: width,
                                            decoration: BoxDecoration(
                                              color: ThemeColors.white,
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(30.r)),
                                              boxShadow: const [
                                                BoxShadow(
                                                    offset: Offset(0.0, 3.0),
                                                    blurRadius: 6,
                                                    color: Color.fromARGB(
                                                        34, 0, 0, 0),
                                                    spreadRadius: 2)
                                              ],
                                              //   topLeft: Radius.circular(40.0),
                                              // bottomLeft: Radius.circular(40.0),
                                            ),
                                            child: Row(
                                              children: [
                                                Padding(
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 15.w),
                                                  child: Align(
                                                    alignment: Alignment.center,
                                                    child: svgPicture(
                                                      assetPath: ProfileImage
                                                          .emailEdit,
                                                      color: ThemeColors
                                                          .primaryColor,
                                                      height: 18.h,
                                                      width: 18.h,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: TextField(
                                                    controller: emailController,
                                                    keyboardType: TextInputType
                                                        .emailAddress,
                                                    maxLength: 64,
                                                    cursorColor: ThemeColors
                                                        .primaryColor,
                                                    style: TextStyle(
                                                        fontFamily:
                                                            Constant.fontFamily,
                                                        color: ThemeColors
                                                            .primaryColor,
                                                        fontSize: 13.sp),
                                                    decoration: InputDecoration(
                                                      counterText: '',
                                                      hintText:
                                                          "Enter your email address",
                                                      contentPadding:
                                                          const EdgeInsets.all(
                                                              0),
                                                      hintStyle: const TextStyle(
                                                          fontFamily: Constant
                                                              .fontFamily,
                                                          color: Colors.black),
                                                      //<-- SEE HERE
                                                      labelStyle: const TextStyle(
                                                          fontFamily: Constant
                                                              .fontFamily,
                                                          color: Colors.black),
                                                      filled: true,
                                                      fillColor: Colors.white,
                                                      border: OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide.none,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      50.r)),
                                                    ),
                                                    onChanged: (val) {
                                                      setState(() {
                                                        email = val;
                                                      });
                                                    },
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: 5.h,
                                        ),
                                        Prefrences(
                                          emailOptIn: widget.emailOptIn,
                                          smsOptIn: widget.smsOptIn,
                                          // marketingOptIn:
                                          //     widget.marketingOptIn
                                        ),
                                        SizedBox(
                                          height: 5.h,
                                        ),
                                        Padding(
                                          padding: EdgeInsets.only(
                                              top: 8.h, bottom: 15.h),
                                          child: SizedBox(
                                            height: 34.w,
                                            width: 120.w,
                                            child: ElevatedButton(
                                                style: ButtonStyle(
                                                    backgroundColor:
                                                        WidgetStateProperty.all(
                                                            ThemeColors
                                                                .secondaryColor),
                                                    shape: WidgetStateProperty.all<
                                                            RoundedRectangleBorder>(
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              50),
                                                    ))),
                                                onPressed: () async {
                                                  String errorMessage =
                                                      await Common
                                                          .messageTable
                                                          .getMessagesByCode(
                                                              '100');

                                                  if (await RXCommon
                                                          .isInternetConnected() ==
                                                      false) {
                                                    PopUpWidgets.iosStylePopup(
                                                        context,
                                                        await RXP2AppSpecific
                                                            .getSystemName(),
                                                        errorMessage);
                                                  } else {
                                                    String emailErrorMessage =
                                                        await Common
                                                            .messageTable
                                                            .getMessagesByCode(
                                                                '229');
                                                    String mobileErrorMessage =
                                                        await Common
                                                            .messageTable
                                                            .getMessagesByCode(
                                                                '230');
                                                    if (emailErrorMessage ==
                                                        'Unknown Response') {
                                                      emailErrorMessage =
                                                          'Your email address is not a valid address. Please try again';
                                                    }

                                                    if (mobileErrorMessage ==
                                                        'Unknown Response') {
                                                      mobileErrorMessage =
                                                          ' Your phone number is not a valid number. Please try again';
                                                    }
                                                    bool isEmailValid(
                                                        String email) {
                                                      String emailPattern =
                                                          r'^[\w-]+(\.[\w-]+)*@([\w-]+\.)+[a-zA-Z]{2,7}$';
                                                      RegExp regex =
                                                          RegExp(emailPattern);
                                                      return regex
                                                          .hasMatch(email);
                                                    }

                                                    // Validate mobile number
                                                    bool isMobileValid(
                                                        String mobile) {
                                                      // Check if the mobile number is 8 digits and starts with "04"
                                                      return mobile.length ==
                                                              10 &&
                                                          mobile
                                                              .startsWith("04");
                                                    }

                                                    // Validate both email and mobile
                                                    if (!isMobileValid(
                                                        mobileController
                                                            .text)) {
                                                      // Show error popup for invalid mobile number
                                                      PopUpWidgets
                                                          .iosStylePopup(
                                                        context,
                                                        await RXP2AppSpecific
                                                            .getSystemName(),
                                                        mobileErrorMessage,
                                                      );
                                                    } else if (!isEmailValid(
                                                        emailController.text)) {
                                                      // Show error popup for invalid email
                                                      PopUpWidgets
                                                          .iosStylePopup(
                                                        context,
                                                        await RXP2AppSpecific
                                                            .getSystemName(),
                                                        emailErrorMessage,
                                                      );
                                                    } else {
                                                      SharedPreferences prefs =
                                                          await SharedPreferences
                                                              .getInstance();
                                                      int emailopt = prefs.getBool(
                                                                  'isSwitched2') ==
                                                              true
                                                          ? 1
                                                          : 0;
                                                      int smsopt = prefs.getBool(
                                                                  'isSwitched1') ==
                                                              true
                                                          ? 1
                                                          : 0;
                                                      Map<String, dynamic>
                                                          registerUpdateRequestData =
                                                          {};

                                                      registerUpdateRequestData[
                                                              'purpose'] =
                                                          /* PATRON_UPDATEPROFILE */
                                                          'U';
                                                      registerUpdateRequestData[
                                                              'appSystemID'] =
                                                          Constant.systemID;

                                                      registerUpdateRequestData[
                                                              'appSpecificVersion'] =
                                                          await RXP2AppSpecific
                                                              .getAppSpecificVersion();
                                                      registerUpdateRequestData[
                                                              'appSpecificBuild'] =
                                                          await RXP2AppSpecific
                                                              .getAppSpecificBuild();
                                                      registerUpdateRequestData[
                                                              'deviceType'] =
                                                          'RXMEMBER';
                                                      registerUpdateRequestData[
                                                              'skinType'] =
                                                          await RXP2AppSpecific
                                                              .getSkinType();

                                                      registerUpdateRequestData[
                                                          'emailid'] = email;
                                                      registerUpdateRequestData[
                                                              'phonenumber'] =
                                                          mobile;
                                                      registerUpdateRequestData[
                                                              'emailOptIn'] =
                                                          emailopt;
                                                      registerUpdateRequestData[
                                                          'smsOptIn'] = smsopt;

                                                      // Perform your asynchronous operation, e.g., making a network request
                                                      CommandCall cmd =
                                                          CommandCall();
                                                      openLoadingDialog(
                                                          context);

                                                      // Perform your asynchronous operation, e.g., making a network request
                                                      var response = await cmd
                                                          .get723requestdata(
                                                              registerUpdateRequestData);

                                                      // Dismiss the loading dialog

                                                      // Dismiss the loading dialog
                                                      Navigator.of(context,
                                                              rootNavigator:
                                                                  true)
                                                          .pop();
                                                      // setState(() {
                                                      //   isShowEditProfilePopup = true;
                                                      // });
                                                      if (response[
                                                              "errorCode"] ==
                                                          '0') {
                                                        Navigator.of(context)
                                                            .pop();

                                                        Future.delayed(
                                                            const Duration(
                                                                milliseconds:
                                                                    500),
                                                            () async {
                                                          PopUpWidgets
                                                              .iosStylePopup(
                                                            RXP2AppSpecific
                                                                .profileViewContext,
                                                            await RXP2AppSpecific
                                                                .getSystemName(),
                                                            "Profile updated successfully",
                                                          );
                                                        });
                                                      } else {
                                                        var errorMessage = await Common
                                                            .messageTable
                                                            .getMessagesByCode(
                                                                response[
                                                                    "errorCode"]);
                                                        PopUpWidgets
                                                            .iosStylePopup(
                                                          RXP2AppSpecific
                                                              .profileViewContext,
                                                          await RXP2AppSpecific
                                                              .getSystemName(),
                                                          errorMessage
                                                              .toString(),
                                                        );
                                                      }

                                                      // Show success popup after a short delay

                                                      // safePop(context);

                                                      // Show success message

                                                      // Navigate to the next screen
                                                      // Navigator.push(
                                                      //   context,
                                                      //   MaterialPageRoute(
                                                      //       builder: (context) {
                                                      //     return CustomWidgetExample(
                                                      //       menuScreenContext:
                                                      //           context,
                                                      //       initIndex: 1,
                                                      //     );
                                                      //   }),
                                                      // );
                                                    }
                                                  }
                                                },
                                                child: Text(
                                                  textScaler:
                                                      const TextScaler.linear(
                                                          1.0),
                                                  'SAVE',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontFamily:
                                                        Constant.fontFamily,
                                                    fontSize: 14.sp,
                                                    color:
                                                        ThemeColors.textColor,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                )),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ))))),
                  Positioned(
                    left: Constants.padding,
                    right: Constants.padding,
                    child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                                blurRadius: 8.r,
                                offset: const Offset(0.0, 2.0),
                                color: const Color.fromARGB(29, 0, 0, 0),
                                spreadRadius: 5.r)
                          ],
                        ),
                        child: CircleAvatar(
                          backgroundColor: const Color.fromARGB(63, 0, 0, 0),
                          foregroundColor: Colors.white,
                          radius: 45.r,
                          child: CircleAvatar(
                            backgroundColor: ThemeColors.secondaryColor,
                            radius: 120.r,
                            child: svgPicture(
                              assetPath: ProfileImage.edit,
                              color: ThemeColors.black,
                              height: 38.w,
                              width: 38.w,
                            ),
                          ),
                        )),
                  ),
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 30,
                          color: Color.fromARGB(255, 255, 255, 255),
                        ),
                        onPressed: () async {
                          Navigator.pop(context);

                          var getSwitch1 =
                              await Common.getPreferenceBool('switch1');

                          Common.setPreferenceBool('isSwitched1', getSwitch1);

                          var getSwitch2 =
                              await Common.getPreferenceBool('switch2');

                          Common.setPreferenceBool('isSwitched2', getSwitch2);
                          var getSwitch3 =
                              await Common.getPreferenceBool('switch3');

                          Common.setPreferenceBool('isSwitched3', getSwitch3);
                          var getSwitch4 =
                              await Common.getPreferenceBool('switch4');

                          Common.setPreferenceBool('isSwitched4', getSwitch4);
                        }),
                  ),
                ],
              ),
            ),
          )),
    );
  }
}
