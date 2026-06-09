import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kbbc/app/constant/colors.dart';
import 'package:kbbc/app/utils/safe_pop.dart';
import 'package:kbbc/persistentBottomNavigationBar/persistent_tab_view.dart';
import 'package:kbbc/screens/loadingscreen.dart';
import 'package:pinput/pinput.dart';
// import 'package:rxp2_comms/commonheader.dart';
import 'package:rxp2_common/rxcommon.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/constant/constant.dart';
import '../command_call.dart';
import '../common/rxp2appspecific.dart';
import '../custom-widget-tabs.widget.dart';

// ignore: must_be_immutable
class MyVerify extends StatefulWidget {
  final String phone;

  const MyVerify({
    super.key,
    required this.phone,
    //required this.dirPath,
  });

  //late String dirPath;

  @override
  State<MyVerify> createState() => _MyVerifyState();
}

class _MyVerifyState extends State<MyVerify> {
  final FirebaseAuth auth = FirebaseAuth.instance;
  String? verificationCode;
  String verify = "";
  String code = '';
  final String _errorMessage = '';
  bool isCommandLoading = false;
  final TextEditingController _pinPutController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: const TextStyle(
          fontFamily: Constant.fontFamily,
          fontSize: 20,
          color: Color.fromRGBO(0, 0, 0, 1),
          fontWeight: FontWeight.w600),
      decoration: BoxDecoration(
        border: Border.all(
            color: const Color.fromARGB(255, 169, 169, 169) /* , width: 2 */),
        borderRadius: BorderRadius.circular(10),
      ),
    );
    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: ThemeColors.primaryColor, width: 2),
      borderRadius: BorderRadius.circular(8),
    );

    // final submittedPinTheme = defaultPinTheme.copyWith(
    //   decoration: defaultPinTheme.decoration?.copyWith(
    //     color: Color.fromRGBO(255, 255, 255, 1),
    //   ),
    // );

    return isCommandLoading
        ? const LoadingScreen()
        : Padding(
            padding: EdgeInsets.only(left: 25.w, right: 25.w, top: 35.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const Text(
                  "The OTP will be sent to your registered mobile number. Please enter the code below.",
                  textScaler: TextScaler.linear(1.0),
                  style: TextStyle(
                    fontFamily: Constant.fontFamily,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(
                  height: 25.w,
                ),
                Text(
                  _errorMessage,
                  textScaler: const TextScaler.linear(1.0),
                  style: TextStyle(
                      fontFamily: Constant.fontFamily,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color.fromARGB(255, 255, 7, 7)),
                ),
                SizedBox(
                  height: 25.w,
                ),
                Pinput(
                  length: 6,
                  defaultPinTheme: defaultPinTheme,
                  focusedPinTheme: focusedPinTheme,
                  /* submittedPinTheme: submittedPinTheme, */
                  controller: _pinPutController,
                  pinAnimationType: PinAnimationType.fade,
                  onSubmitted: (pin) async {
                    try {
                      await FirebaseAuth.instance
                          .signInWithCredential(PhoneAuthProvider.credential(
                              verificationId: verificationCode!, smsCode: pin))
                          .then((value) async {
                        if (value.user != null) {
                          try {
                            PhoneAuthCredential credential =
                                PhoneAuthProvider.credential(
                                    verificationId: verify, smsCode: code);

                            // Sign the user in (or link) with the credential
                            final UserCredential userCredential =
                                await FirebaseAuth.instance
                                    .signInWithCredential(credential);
                            if (kDebugMode) {
                              debugPrint(userCredential.toString());
                            }

                            //  {
                            // OTP verification successful, proceed with authentication
                            Map<String, dynamic> registerRequestData = {};

                            registerRequestData['phoneno'] = widget.phone;
                            registerRequestData['purpose'] =
                                PATRON_SIGNIN_PURPOSE;
                            registerRequestData['appSystemID'] =
                                Constant.systemID;
                            //registerRequestData['patronType'] = "PHONE";
                            registerRequestData['appSpecificVersion'] =
                                await RXP2AppSpecific.getAppSpecificVersion();
                            registerRequestData['appSpecificBuild'] =
                                await RXP2AppSpecific.getAppSpecificBuild();
                            registerRequestData['deviceType'] = 'RXMEMBER';
                            registerRequestData['skinType'] =
                                await RXP2AppSpecific.getSkinType();
                            registerRequestData['isLoggedIn'] = '1';
                            CommandCall cmd = CommandCall();
                            setState(() {
                              isCommandLoading =
                                  true; // Set loading to true when the button is pressed
                            });
                            final result = await cmd
                                .get871requestdata(registerRequestData);
                            setState(() {
                              isCommandLoading =
                                  false; // Set loading to false after the function completes
                            });
                            if (result['errorCode'] == '0' &&
                                result['serverResult'] == true) {
                              if (await Common.userInfoTable.isRegistered()) {
                                if (!context.mounted) return;
                                PersistentNavBarNavigator.pushNewScreen(
                                  context,
                                  screen: CustomWidgetExample(
                                    menuScreenContext: context,
                                    initIndex: 4,
                                  ),
                                  pageTransitionAnimation:
                                      PageTransitionAnimation.cupertino,
                                );
                                setState(() {});
                              }
                            } else if (result['responseData'] == '' &&
                                result['serverResult'] == false) {
                              if (!context.mounted) return;
                              RXP2AppSpecific.handleSignIn(
                                  result['errorCode'],
                                  result['responseData'],
                                  result['serverResult'].toString(),
                                  context);
                            } else if (result['responseData'].isNotEmpty &&
                                result['serverResult'] == false) {
                              if (!context.mounted) return;
                              RXP2AppSpecific.handleSignIn(
                                  result['errorCode'],
                                  result['responseData'],
                                  result['serverResult'].toString(),
                                  context);
                            }
                            // } else {
                            //   // OTP verification failed, prompt user to enter OTP again
                            //   setState(() {
                            //     _errorMessage = "Email can not be empty";
                            //   });
                            // }
                          } catch (e) {
                            // ignore: avoid_print
                            debugPrint('Error otp');
                          }
                        }
                      });
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(
                        e.toString(),
                        textScaler: const TextScaler.linear(1.0),
                      )));
                    }
                  },
                  pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                  showCursor: true,
                  onCompleted: (pin) {
                    setState(() {
                      code = pin;
                    });
                    if (kDebugMode) {
                      debugPrint(code);
                    }
                  },
                ),
                const SizedBox(
                  height: 30,
                ),
                SizedBox(
                  width: 180,
                  height: 46,
                  child: ElevatedButton(
                    style: ButtonStyle(
                        backgroundColor:
                            WidgetStateProperty.all(ThemeColors.primaryColor),
                        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                            RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                          // side: const BorderSide(
                          //     color: Color.fromARGB(255, 255, 255, 255))
                        ))),
                    onPressed: () async {
                      try {
                        final prefs = await SharedPreferences.getInstance();
                        PhoneAuthCredential credential =
                            PhoneAuthProvider.credential(
                                verificationId: verify, smsCode: code);

                        // Sign the user in (or link) with the credential
                        final UserCredential userCredential = await FirebaseAuth
                            .instance
                            .signInWithCredential(credential);

                        String mobileno =
                            userCredential.user!.phoneNumber.toString();

                        await prefs.setString('mobileno', mobileno);

                        // if (userCredential != null) {
                        // OTP verification successful, proceed with authentication
                        Map<String, dynamic> registerRequestData = {};

                        registerRequestData['phoneno'] =
                            userCredential.user!.phoneNumber;
                        registerRequestData['firebaseUUID'] =
                            userCredential.user!.uid;
                        registerRequestData['purpose'] = PATRON_SIGNIN_PURPOSE;
                        registerRequestData['appSystemID'] = Constant.systemID;
                        //registerRequestData['patronType'] = "PHONE";
                        registerRequestData['appSpecificVersion'] =
                            await RXP2AppSpecific.getAppSpecificVersion();
                        registerRequestData['appSpecificBuild'] =
                            await RXP2AppSpecific.getAppSpecificBuild();
                        registerRequestData['deviceType'] = 'RXMEMBER';
                        registerRequestData['skinType'] =
                            await RXP2AppSpecific.getSkinType();
                        registerRequestData['isLoggedIn'] = '1';

                        CommandCall cmd = CommandCall();
                        setState(() {
                          isCommandLoading =
                              true; // Set loading to true when the button is pressed
                        });
                        final result =
                            await cmd.get871requestdata(registerRequestData);
                        setState(() {
                          isCommandLoading =
                              false; // Set loading to false after the function completes
                        });
                        if (result['errorCode'] == '0' &&
                            result['serverResult'] == true) {
                          if (await Common.userInfoTable.isRegistered()) {
                            if (!context.mounted) return;
                            PersistentNavBarNavigator.pushNewScreen(
                              context,
                              screen: CustomWidgetExample(
                                menuScreenContext: context,
                                initIndex: 4,
                              ),
                              pageTransitionAnimation:
                                  PageTransitionAnimation.cupertino,
                            );
                            setState(() {});
                          }
                        } else if (result['responseData'] == '' &&
                            result['serverResult'] == false) {
                          if (!context.mounted) return;
                          RXP2AppSpecific.handleSignIn(
                              result['errorCode'],
                              result['responseData'],
                              result['serverResult'].toString(),
                              context);
                        } else if (result['responseData'].isNotEmpty &&
                            result['serverResult'] == false) {
                          if (!context.mounted) return;
                          RXP2AppSpecific.handleSignIn(
                              result['errorCode'],
                              result['responseData'],
                              result['serverResult'].toString(),
                              context);
                        }
                        // } else {
                        //   // OTP verification failed, prompt user to enter OTP again
                        //   setState(() {
                        //     _errorMessage = "Email can not be empty";
                        //   });
                        //   // if (kDebugMode) {
                        //   //   debugPrint('Wrong otp');
                        //   // }
                        // }
                      } catch (e) {
                        // ignore: avoid_print
                        debugPrint('Error otp');
                      }
                    },
                    child: Text(
                      'SUBMIT',
                      textScaler: const TextScaler.linear(1.0),
                      style: TextStyle(
                          fontFamily: Constant.fontFamily,
                          fontSize: 12.sp,
                          color: ThemeColors.white,
                          fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                SizedBox(
                  height: 10.w,
                ),
                TextButton(
                  style: const ButtonStyle(
                      overlayColor: WidgetStatePropertyAll(
                          Color.fromARGB(28, 2, 158, 220))),
                  child: const Text(
                    'Go back',
                    textScaler: TextScaler.linear(1.0),
                    style: TextStyle(color: Colors.black, fontSize: 15),
                  ),
                  onPressed: () {
                    safePop(context);
                  },
                )
              ],
            ),
          );
  }

  Future<void> _verifyPhone() async {
    await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: widget.phone.replaceAll('04', '+614'),
        // '+614${widget.phone}',
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            UserCredential userCredential =
                await FirebaseAuth.instance.signInWithCredential(credential);
            if (userCredential.user != null) {
              Map<String, dynamic> registerRequestData = {};

              registerRequestData['purpose'] = PATRON_SIGNIN_PURPOSE;
              registerRequestData['appSystemID'] = Constant.systemID;
              registerRequestData['patronType'] = "PHONE";
              registerRequestData['appSpecificVersion'] =
                  await RXP2AppSpecific.getAppSpecificVersion();
              registerRequestData['appSpecificBuild'] =
                  await RXP2AppSpecific.getAppSpecificBuild();
              registerRequestData['deviceType'] = 'RXMEMBER';
              registerRequestData['skinType'] =
                  await RXP2AppSpecific.getSkinType();
              registerRequestData['isLoggedIn'] = '1';
              CommandCall cmd = CommandCall();
              setState(() {
                isCommandLoading =
                    true; // Set loading to true when the button is pressed
              });
              final result = await cmd.get871requestdata(registerRequestData);
              setState(() {
                isCommandLoading =
                    false; // Set loading to false after the function completes
              });
              if (result['errorCode'] == '0' &&
                  result['serverResult'] == true) {
                if (await Common.userInfoTable.isRegistered()) {
                  if (!mounted) return;
                  PersistentNavBarNavigator.pushNewScreen(
                    context,
                    screen: CustomWidgetExample(
                      menuScreenContext: context,
                      initIndex: 4,
                    ),
                  );
                  setState(() {});
                }
              } else if (result['responseData'] == '' &&
                  result['serverResult'] == false) {
                if (!mounted) return;
                RXP2AppSpecific.handleSignIn(
                    result['errorCode'],
                    result['responseData'],
                    result['serverResult'].toString(),
                    context);
              } else if (result['responseData'].isNotEmpty &&
                  result['serverResult'] == false) {
                if (!mounted) return;
                RXP2AppSpecific.handleSignIn(
                    result['errorCode'],
                    result['responseData'],
                    result['serverResult'].toString(),
                    context);
              }
            }
          } catch (e) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(
              'Error signing in: ${e.toString()}',
              textScaler: const TextScaler.linear(1.0),
            )));
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          // ignore: avoid_print
          debugPrint(e.message);
        },
        codeSent: (String? verficationID, [int? forceResendingToken]) async {
          setState(() {
            verificationCode = verficationID;
            verify = verificationCode!;
            // ignore: avoid_print
            debugPrint(verify);
          });
        },
        codeAutoRetrievalTimeout: (String verificationID) {
          setState(() {
            verificationCode = verificationID;
          });
        },
        timeout: const Duration(seconds: 10));
  }

  @override
  void initState() {
    super.initState();
    _verifyPhone();
  }
}
