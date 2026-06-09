import 'package:kbbc/app_imports.dart';
import 'dart:async';
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:kbbc/app/constant/strings.dart';
import 'package:kbbc/new_ui/new_ui.dart';
import 'package:kbbc/popup/points_transfer.dart';
import 'package:kbbc/popup/sendapplinkSuccess.dart';
import 'package:kbbc/popup/sendapplinkpop.dart';
import 'package:kbbc/popup/sharelink.dart';
import 'package:kbbc/popup/sharelinksuccess.dart';
import 'package:flutter_zxing/flutter_zxing.dart';
import 'package:kbbc/common/zxing_qr_code.dart';
import 'package:screen_protector/screen_protector.dart';

import '../app/constant/asset_images.dart';
import '../new_ui/theme/app_colors.dart';
import '../common/widget/custom_text.dart';
import '../common/widget/svg_image.dart';
import '../popup_browser.dart';

bool beaconPopups = false;
// final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class PopUpWidgets {
  static BuildContext? attendanceTicketPopupContext;
  static BuildContext? attendancePointsPopupContext;
  static BuildContext? attendanceGamePopupContext;
  static BuildContext? ticketSuccessPopupContext;
  static BuildContext? ticketWithQrPopupContext;
  static BuildContext? ticketWithOutQrPopupContext;
  static BuildContext? gameSuccessPointPopupContext;
  static BuildContext? gameSuccessTicketPopupContext;
  static BuildContext? gameFailurePopupContext;
  static BuildContext? registrationGamePopupContext;
  static BuildContext? beaconPopUpContext;
  static BuildContext? userLoginGamePopupContext;
  static BuildContext? showHtmlPagePopUp;
  static BuildContext? iosStylePopupContext;
  static BuildContext? shareLinkPopupContext;
  static BuildContext? notificationPermissionPopupContext;

  static bool isThereCurrentDialogShowing(BuildContext context) {
    try {
      bool isCurrentDialogShowing = (ModalRoute.of(context)?.isCurrent == true);
      return isCurrentDialogShowing;
    } catch (e) {
      debugPrint("Error in checking if there's a dialog showing : $e");
      return false;
    }
  }

  // static final GlobalKey<MyDialogWidgetState> attendanceTicketPopupKey =
  // GlobalKey<MyDialogWidgetState>();
  static final GlobalKey<FormState> ticketSuccessPopupKey =
      GlobalKey<FormState>();
  static final GlobalKey<FormState> ticketWithQrPopupKey =
      GlobalKey<FormState>();
  static final GlobalKey<FormState> ticketWithOutQrPopupKey =
      GlobalKey<FormState>();
  static final GlobalKey<FormState> attendancePointsPopupKey =
      GlobalKey<FormState>();
  static final GlobalKey<FormState> attendanceTicketPopupKey =
      GlobalKey<FormState>();
  static final GlobalKey<FormState> attendanceGamePopupKey =
      GlobalKey<FormState>();
  static final GlobalKey<FormState> gameSuccessPointPopupKey =
      GlobalKey<FormState>();
  static final GlobalKey<FormState> gameSuccessTicketPopupKey =
      GlobalKey<FormState>();
  static final GlobalKey<FormState> gameFailurePopupKey =
      GlobalKey<FormState>();
  static final GlobalKey<FormState> registrationGamePopupKey =
      GlobalKey<FormState>();
  static final GlobalKey<FormState> beaconPopUpKey = GlobalKey<FormState>();

  /// CREATED BY: SIVAKUMAR CHIDAMBARAM
  /// DATE: 14-JUN-2023 03.00 PM IST
  /// PURPOSE: TO USE TICKET SUCCESS POPUP
  /// REMARKS: CREATING (ticketSuccess) POPUP WIDGET
  /// VERSION: 1.0.0+8
  static Future<void> ticketSuccess(BuildContext context,
      {required title,
      required imgUrl,
      required content,
      Function()? close,
      Function()? ok}) async {
    await GlobalController.withQrProfileHiddenDuring(() async {
      await showDialog<void>(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          ticketSuccessPopupContext = context;
          return _ThemedTicketSuccessPopup(
            title: title,
            imageUrl: imgUrl,
            content: content,
            onClose: close ?? () => Navigator.of(context).pop(),
            onAction: ok,
            actionText: 'Go to ${Strings.footerTextIndex2}',
          );
        },
      );
    });
  }

  /// CREATED BY: SIVAKUMAR CHIDAMBARAM
  /// DATE: 15-JUN-2023 08.00 AM IST
  /// PURPOSE: TO USE TICKET WITH QR POPUP
  /// REMARKS: CREATING (ticketWithQr) POPUP WIDGET
  /// VERSION: 1.0.0+8
  static Future<void> ticketWithQr(BuildContext context,
      {required qrData,
      required content,
      required imgUrl,
      required ticketCount}) async {
    await GlobalController.withQrProfileHiddenDuring(() async {
      await showDialog<void>(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          ticketWithQrPopupContext = context;
          return _ThemedTicketWithQrPopup(
            qrData: qrData,
            content: content,
            imageUrl: imgUrl,
            ticketCount: ticketCount,
          );
        },
      );
    });
  }

  static Future<void> HtmlPagePopUp(BuildContext context,
      {required title,
      required patronAuthData,
      required previewImagePath,
      required transId,
      required itemType}) async {
    // ignore: unused_local_variable
    bool isPlaying = true;

    await GlobalController.withQrProfileHiddenDuring(() async {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          showHtmlPagePopUp = context;
          return Dialog(
            backgroundColor: Colors.transparent,

            insetPadding: const EdgeInsets.only(
                top: 56.0, left: 20, right: 20, bottom: 100),
            // shape: RoundedRectangleBorder(
            //   borderRadius: BorderRadius.circular(16.0),
            // ),

            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.all(
                  Radius.circular(10),
                ),
                border: Border.all(
                  color: ThemeColors.borderColor, // Set the border color
                  width: 7.0, // Set the border width
                ),
              ),
              child: Stack(
                children: [
                  // PDFViewer content
                  // PDFViewerCachedFromUrl(url: url, title: title),
                  PopUpBrowserViewWidget(
                    title: title,
                    htmlData: patronAuthData,
                    hideStatus: false,
                    previewImagePath: previewImagePath,
                    transId: transId,
                    itemType: itemType,
                    updateInfoString: "",
                  ),

                  // Close button in the top-right corner
                  Positioned(
                    top: 8.0,
                    right: 8.0,
                    child: IconButton(
                      highlightColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      icon: svgPicture(
                        assetPath: DefaulImage.gameClose,
                        color: ThemeColors.secondaryColor,
                        height: 30.w,
                        fit: BoxFit.contain,
                      ),
                      onPressed: () async {
                        Navigator.of(context, rootNavigator: true).pop();
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  /// CREATED BY: SIVAKUMAR CHIDAMBARAM
  /// DATE: 16-JUN-2023 11.55 AM IST
  /// PURPOSE: TO USE TICKET WITHOUT QR POPUP
  /// REMARKS: CREATING (ticketWithOutQr) POPUP WIDGET
  /// VERSION: 1.0.0+8
  static Future<void> ticketWithOutQr(BuildContext context,
      {required title,
      required content,
      required imgUrl,
      required ticketCount}) async {
    await GlobalController.withQrProfileHiddenDuring(() async {
      await showDialog<void>(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          ticketWithOutQrPopupContext = context;
          return _ThemedTicketWithoutQrPopup(
            title: title,
            content: content,
            imageUrl: imgUrl,
            ticketCount: ticketCount,
          );
        },
      );
    });
  }

  /// CREATED BY: SIVAKUMAR CHIDAMBARAM
  /// DATE: 16-JUN-2023 12.40 PM IST
  /// PURPOSE: TO USE ATTENDANCE RELATED POPUP'S
  /// REMARKS: CREATING ALL IN ONE (attendancePopup) POPUP WIDGET
  /// VERSION: 1.0.0+8
  static Future<void> attendancePoints(BuildContext context,
      {required String title,
      required points,
      Function()? onPressed,
      Function()? close}) async {
    await GlobalController.withQrProfileHiddenDuring(() async {
      await showDialog<void>(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          attendancePointsPopupContext = context;
          return _ThemedGameSuccessPopup(
            title: 'Hi, $title',
            preValueText: "You've earned",
            value: points,
            valueLabel: 'Point(s)',
            iconType: 'points',
            onClose: close ?? () => Navigator.of(context).pop(),
            onAction: onPressed,
            actionText: 'Go to ${Strings.footerTextIndex3}',
          );
        },
      );
    });
  }

  /// CREATED BY: SIVAKUMAR CHIDAMBARAM
  /// DATE: 16-JUN-2023 12.40 PM IST
  /// PURPOSE: TO USE ATTENDANCE RELATED POPUP'S
  /// REMARKS: CREATING ALL IN ONE (attendancePopup) POPUP WIDGET
  /// VERSION: 1.0.0+8
  static Future<void> attendanceTicket(BuildContext context,
      {required String title,
      required count,
      UIMsgStackData? uiMsgStack,
      Function()? onPressed,
      Function()? close}) async {
    await GlobalController.withQrProfileHiddenDuring(() async {
      await showDialog<void>(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          attendanceTicketPopupContext = context;
          return _ThemedGameSuccessPopup(
            title: 'Hi, $title',
            preValueText: "You've earned",
            value: count,
            valueLabel: 'Ticket(s)',
            iconType: 'ticket',
            onClose: close ?? () => Navigator.of(context).pop(),
            onAction: onPressed,
            actionText: 'Go to ${Strings.footerTextIndex2}',
          );
        },
      );
    });
  }

  /// CREATED BY: SIVAKUMAR CHIDAMBARAM
  /// DATE: 16-JUN-2023 12.40 PM IST
  /// PURPOSE: TO USE ATTENDANCE RELATED POPUP'S
  /// REMARKS: CREATING ALL IN ONE (attendancePopup) POPUP WIDGET
  /// VERSION: 1.0.0+8
  static Future<void> attendanceGame(BuildContext context,
      {required String title,
      required gameCount,
      svgPath,
      UIMsgStackData? uiMsgStack,
      Function()? onPressed,
      Function()? close,
      required String buttonText}) async {
    await GlobalController.withQrProfileHiddenDuring(() async {
      await showDialog<void>(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          attendanceGamePopupContext = context;
          return _ThemedGameSuccessPopup(
            title: 'Hi, $title',
            preValueText: "You've Won",
            value: gameCount ?? '',
            valueLabel: 'Chance to Play',
            iconType: 'game',
            svgPath: svgPath,
            onClose: close ?? () => Navigator.of(context).pop(),
            onAction: onPressed,
            actionText: buttonText,
          );
        },
      );
    });
  }

  /// CREATED BY: SIVAKUMAR CHIDAMBARAM
  /// DATE: 16-JUN-2023 12.40 PM IST
  /// PURPOSE: TO USE ATTENDANCE RELATED POPUP'S
  /// REMARKS: CREATING ALL IN ONE (attendancePopup) POPUP WIDGET
  /// VERSION: 1.0.0+8
  static Future<void> gameSuccessPoint(BuildContext context,
      {required point,
      Function()? close,
      Function()? ok,
      required String gameName}) async {
    await GlobalController.withQrProfileHiddenDuring(() async {
      await showDialog<void>(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          gameSuccessPointPopupContext = context;
          return _ThemedGameSuccessPopup(
            title: 'Congratulations! 🎉',
            preValueText: "You've Won",
            value: point,
            valueLabel: 'Point(s)',
            subtitle: 'In $gameName Game',
            iconType: 'points',
            onClose: close ?? () => Navigator.of(context).pop(),
            onAction: ok,
            actionText: 'Go to ${Strings.footerTextIndex3}',
          );
        },
      );
    });
  }

  /// CREATED BY: SIVAKUMAR CHIDAMBARAM
  /// DATE: 16-JUN-2023 12.40 PM IST
  /// PURPOSE: TO USE ATTENDANCE RELATED POPUP'S
  /// REMARKS: CREATING ALL IN ONE (attendancePopup) POPUP WIDGET
  /// VERSION: 1.0.0+8
  static Future<void> gameSuccessTicket(BuildContext context,
      {required ticket,
      Function()? close,
      Function()? ok,
      required gameName}) async {
    await GlobalController.withQrProfileHiddenDuring(() async {
      await showDialog<void>(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          gameSuccessTicketPopupContext = context;
          return _ThemedGameSuccessPopup(
            title: 'Congratulations! 🎉',
            preValueText: "You've Won",
            value: ticket,
            valueLabel: 'Ticket(s)',
            subtitle: 'In $gameName Game',
            iconType: 'ticket',
            onClose: close ?? () => Navigator.of(context).pop(),
            onAction: ok,
            actionText: 'Go to ${Strings.footerTextIndex2}',
          );
        },
      );
    });
  }

  /// CREATED BY: SIVAKUMAR CHIDAMBARAM
  /// DATE: 16-JUN-2023 12.40 PM IST
  /// PURPOSE: TO USE ATTENDANCE RELATED POPUP'S
  /// REMARKS: CREATING ALL IN ONE (attendancePopup) POPUP WIDGET
  /// VERSION: 1.0.0+8
  ///
  static Future<void> gameFailure(BuildContext context,
      {required name,
      Function()? close,
      required message,
      String? svgPath}) async {
    await GlobalController.withQrProfileHiddenDuring(() async {
      await showDialog<void>(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          gameFailurePopupContext = context;
          return _ThemedGameFailurePopup(
            name: name,
            message: message,
            svgPath: svgPath,
            onClose: close ?? () => Navigator.of(context).pop(),
          );
        },
      );
    });
  }

  static Future<void> registrationGame(BuildContext context,
      {required String title,
      required gameCount,
      UIMsgStackData? uiMsgStack,
      Function()? onPressed,
      Function()? close,
      required String buttonText}) async {
    await GlobalController.withQrProfileHiddenDuring(() async {
      await showDialog<void>(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          registrationGamePopupContext = context;
          return _ThemedGameSuccessPopup(
            title: 'Hi, $title',
            preValueText: "Thanks for registering\nYou've Won",
            value: gameCount.toString(),
            valueLabel: 'Chance to Play',
            iconType: 'game',
            svgPath: AppAssets.iconGameReward,
            onClose: close ?? () => Navigator.of(context).pop(),
            onAction: onPressed,
            actionText: buttonText,
          );
        },
      );
    });
  }

  /// CREATED BY: SIVAKUMAR CHIDAMBARAM
  /// DATE: 16-JUN-2023 12.40 PM IST
  /// PURPOSE: TO USE ATTENDANCE RELATED POPUP'S
  /// REMARKS: CREATING ALL IN ONE (attendancePopup) POPUP WIDGET
  /// VERSION: 1.0.0+8
  static Future<void> beaconPopUp(
    BuildContext context, {
    required String title,
    required String content,
    required String confirmTexts,
    required bool registered,
    required String isLogIn,
    Function()? ok,
    required Function()? cancel,
  }) async {
    String formattedContent = handleNewLine(content);
    List<String> titleContent = title.split('|');
    String titleFormattedContent = titleContent.join('\n');

    // Join the list items with a newline to format them for display

    debugPrint('displaytext$formattedContent');
    await GlobalController.withQrProfileHiddenDuring(() async {
      await showDialog<void>(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          beaconPopUpContext = context;
          return StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.only(left: 15.w, right: 15.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: cancel,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(Icons.close, size: 28.w, color: Colors.white),
                            Container(
                              color: const Color.fromARGB(0, 0, 0, 0),
                              height: 50.w,
                              width: 40.w,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        // height: MediaQuery.of(context).size.height * 0.5,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(25),
                            bottomLeft: Radius.circular(25),
                            bottomRight: Radius.circular(25),
                          ),
                          child: ClipRect(
                            child: BackdropFilter(
                              filter:
                                  ImageFilter.blur(sigmaX: 35.0, sigmaY: 35.0),
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: ThemeColors.primaryColor
                                      .withValues(alpha: 0.5),
                                  border: Border.all(
                                    color: ThemeColors.borderColor,
                                    width: 3.0,
                                  ),
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(25),
                                    bottomLeft: Radius.circular(25),
                                    bottomRight: Radius.circular(25),
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(
                                        top: 20.h,
                                        bottom: 10.h,
                                        left: 13.h,
                                        right: 12.h,
                                      ),
                                      child: Text(
                                        titleFormattedContent
                                            .toString()
                                            .replaceAll('[', '')
                                            .replaceAll(']', '')
                                            .replaceAll(', ', ''),
                                        textScaler:
                                            const TextScaler.linear(1.0),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          decoration: TextDecoration.none,
                                          fontFamily: Constant.fontFamily,
                                          fontSize: 20.sp,
                                          fontVariations: const [
                                            FontVariation('wght', 700)
                                          ],
                                          color: const Color.fromARGB(
                                              255, 255, 255, 255),
                                        ),
                                        maxLines: 2,
                                      ),
                                    ),
                                    Padding(
                                        padding: EdgeInsets.only(
                                          top: 10.w,
                                          left: 20.w,
                                          right: 20.w,
                                          bottom: 10.w,
                                        ),
                                        child: TruncatedText(
                                          text: formattedContent,
                                          style: TextStyle(
                                            decoration: TextDecoration.none,
                                            fontFamily: Constant.fontFamily,
                                            fontSize: 15.sp,
                                            fontVariations: const [
                                              FontVariation('wght', 400)
                                            ],
                                            color: Colors.white,
                                          ),
                                        )),
                                    registered == true && isLogIn == '1'
                                        ? Padding(
                                            padding: const EdgeInsets.all(20),
                                            child: ElevatedButton(
                                              onPressed: ok ??
                                                  () {
                                                    if (context.mounted) {
                                                      Navigator.pop(context);
                                                    }
                                                  },
                                              style: ButtonStyle(
                                                backgroundColor:
                                                    WidgetStateProperty
                                                        .all<Color>(ThemeColors
                                                            .secondaryColor),
                                                shape: WidgetStateProperty.all(
                                                  RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            18.0),
                                                  ),
                                                ),
                                              ),
                                              child:
                                                  // ListView(shrinkWrap: true, children: [
                                                  Text(
                                                confirmTexts,
                                                textScaler:
                                                    const TextScaler.linear(
                                                        1.0),
                                                style: const TextStyle(
                                                    fontFamily:
                                                        Constant.fontFamily,
                                                    fontVariations: const [
                                                      FontVariation('wght', 800)
                                                    ],
                                                    fontSize: 14,
                                                    color:
                                                        ThemeColors.textColor),
                                                // ),
                                                // ]
                                              ),
                                            ),
                                          )
                                        : const SizedBox(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 23.w,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    });
  }

  /// CREATED BY: SIVAKUMAR CHIDAMBARAM
  /// DATE: 16-JUN-2023 12.40 PM IST
  /// PURPOSE: TO USE ATTENDANCE RELATED POPUP'S
  /// REMARKS: CREATING ALL IN ONE (attendancePopup) POPUP WIDGET
  /// VERSION: 1.0.0+8
  static Future<void> pointsTransfer(BuildContext context,
      {required pointBalance,
      required memberID,
      required name,
      required imgUrl,
      required title,
      required int minValue,
      required int maxValue,
      required String pointBalanceText,
      required String cardBalanceText}) async {
    await GlobalController.withQrProfileHiddenDuring(() async {
      await showDialog<void>(
        context: context,
        barrierColor: const Color.fromARGB(159, 0, 0, 0),
        barrierDismissible: false,
        builder: (BuildContext context) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(left: 15.w, right: 15.w),
                // ignore: avoid_unnecessary_containers
                child: Container(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop();
                        },
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(Icons.close, size: 27.w, color: Colors.white),
                            Container(
                              color: const Color.fromARGB(0, 0, 0, 0),
                              height: 40.w,
                              width: 40.w,
                            ),
                          ],
                        ),
                      ),
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(25),
                          bottomLeft: Radius.circular(25),
                          bottomRight: Radius.circular(25),
                        ),
                        child: ClipRect(
                          child: BackdropFilter(
                              filter:
                                  ImageFilter.blur(sigmaX: 35.0, sigmaY: 35.0),
                              child: Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: ThemeColors.primaryColor
                                        .withValues(alpha: 0.05),
                                    border: Border.all(
                                      color: ThemeColors.borderColor,
                                      width: 3.0,
                                    ),
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(25),
                                      bottomLeft: Radius.circular(25),
                                      bottomRight: Radius.circular(25),
                                    ),
                                  ),
                                  child: PointTransfer(
                                    min: minValue,
                                    max: maxValue,
                                    pointBalanceText: pointBalanceText,
                                    cardBalanceText: cardBalanceText,
                                    poinBalance: pointBalance,
                                    name: name,
                                    memberID: memberID,
                                    imgUrl: imgUrl,
                                    title: title,
                                  ))),
                        ),
                      ),
                      SizedBox(
                        height: 20.w,
                      )
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      );
    });
  }

  static Future<void> iosStylePopupForCompRedirect(
      BuildContext context,
      String title,
      String content,
      String additionalContent,
      String okButtonName,
      String cancelButtonName,
      {Function()? ok,
      Function()? cancel}) async {
    if (GlobalController.showPopup) {
      Navigator.of(context, rootNavigator: true).pop();
      await Future.delayed(const Duration(milliseconds: 700));
      GlobalController.showPopup = false;
    }

    if (!context.mounted) return;
    if (!GlobalController.showPopup) {
      GlobalController.showPopup = true;

      await GlobalController.withQrProfileHiddenDuring(() async {
        await showDialog(
          barrierDismissible: false,
          context: context,
          builder: (BuildContext dialogCtx) {
            iosStylePopupContext = dialogCtx;
            return PopScope(
              canPop: false,
              child: CupertinoAlertDialog(
                title: Column(
                  children: <Widget>[
                    Text(
                      title,
                      textScaler: const TextScaler.linear(1.0),
                    ),
                  ],
                ),
                content: Column(
                  children: <Widget>[
                    Text(
                      content,
                      textScaler: const TextScaler.linear(1.0),
                    ),
                  ],
                ),
                actions: <Widget>[
                  CupertinoDialogAction(
                    onPressed: () {
                      Navigator.of(dialogCtx).pop();
                      cancel?.call();
                    },
                    child: Text(
                      cancelButtonName,
                      textScaler: const TextScaler.linear(1.0),
                      style: const TextStyle(
                        color: ThemeColors.textColor,
                        fontVariations: const [FontVariation('wght', 700)],
                      ),
                    ),
                  ),
                  CupertinoDialogAction(
                    onPressed: () {
                      Navigator.of(dialogCtx).pop();
                      ok?.call();
                    },
                    child: Text(
                      okButtonName,
                      textScaler: const TextScaler.linear(1.0),
                      style: const TextStyle(
                        color: ThemeColors.textColor,
                        fontVariations: const [FontVariation('wght', 700)],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      });

      GlobalController.showPopup = false;
    }
  }

  static Future<void> pointsTransferSuccess(BuildContext context,
      {required points,
      required memberID,
      required name,
      required successMsg}) async {
    await GlobalController.withQrProfileHiddenDuring(() async {
      await showDialog<void>(
        context: context,
        barrierColor: const Color.fromARGB(159, 0, 0, 0),
        barrierDismissible: false,
        builder: (BuildContext context) {
          return Padding(
            padding: EdgeInsets.only(left: 15.w, right: 15.w),
            // ignore: avoid_unnecessary_containers
            child: Container(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SizedBox(
                    height: 50.w,
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(Icons.close, size: 27.w, color: Colors.white),
                        Container(
                          color: const Color.fromARGB(0, 0, 0, 0),
                          height: 40.w,
                          width: 40.w,
                        ),
                      ],
                    ),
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
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: ThemeColors.primaryColor
                                    .withValues(alpha: 0.05),
                                border: Border.all(
                                  color: ThemeColors.borderColor,
                                  width: 3.0,
                                ),
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(25),
                                  bottomLeft: Radius.circular(25),
                                  bottomRight: Radius.circular(25),
                                ),
                              ),
                              child: Column(children: <Widget>[
                                Padding(
                                  padding: EdgeInsets.only(
                                    top: 20.w,
                                    left: 10.w,
                                    right: 10.w,
                                    bottom: 8.w,
                                  ),
                                  child: Text(
                                    name,
                                    textScaler: const TextScaler.linear(1.0),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: Constant.fontFamily,
                                      fontSize: 16.sp,
                                      fontVariations: const [
                                        FontVariation('wght', 500)
                                      ],
                                      color: const Color.fromARGB(
                                          255, 255, 255, 255),
                                    ),
                                    maxLines: 2,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(
                                    left: 10.w,
                                    right: 10.w,
                                    bottom: 0,
                                  ),
                                  child: Text(
                                    'Membership #$memberID',
                                    textScaler: const TextScaler.linear(1.0),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: Constant.fontFamily,
                                      fontSize: 16.sp,
                                      fontVariations: const [
                                        FontVariation('wght', 500)
                                      ],
                                      color: const Color.fromARGB(
                                          255, 255, 255, 255),
                                    ),
                                    maxLines: 2,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(
                                    top: 40.w,
                                    left: 10.w,
                                    right: 10.w,
                                    bottom: 40.w,
                                  ),
                                  child: Text(
                                    '\$$points',
                                    textScaler: const TextScaler.linear(1.0),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: Constant.fontFamily,
                                      fontSize: 40.sp,
                                      fontVariations: const [
                                        FontVariation('wght', 600)
                                      ],
                                      color: ThemeColors.white,
                                    ),
                                    maxLines: 2,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(
                                    left: 15.w,
                                    right: 15.w,
                                    bottom: 20.w,
                                  ),
                                  child: Text(
                                    successMsg,
                                    textScaler: const TextScaler.linear(1.0),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontFamily: Constant.fontFamily,
                                        fontSize: 15.sp,
                                        decoration: TextDecoration.none,
                                        fontVariations: const [
                                          FontVariation('wght', 300)
                                        ],
                                        color: const Color.fromARGB(
                                            255, 255, 255, 255)),
                                    maxLines: 2,
                                  ),
                                ),
                                Padding(
                                  padding:
                                      EdgeInsets.only(bottom: 30.w, top: 5.w),
                                  child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.of(context,
                                                rootNavigator: true)
                                            .pop();
                                      },
                                      style: ButtonStyle(
                                          backgroundColor:
                                              WidgetStateProperty.all<Color>(
                                                  ThemeColors.secondaryColor),
                                          shape: WidgetStateProperty.all(
                                              RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(30.0),
                                          ))),
                                      child: Text(
                                        '   OK   ',
                                        textScaler:
                                            const TextScaler.linear(1.0),
                                        style: TextStyle(
                                            fontFamily: Constant.fontFamily,
                                            fontVariations: const [
                                              FontVariation('wght', 800)
                                            ],
                                            fontSize: 14.sp,
                                            color: ThemeColors.textColor),
                                      )),
                                ),
                              ]))),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  /// CREATED BY: SIVAKUMAR CHIDAMBARAM
  /// DATE: 16-JUN-2023 12.40 PM IST
  /// PURPOSE: TO USE ATTENDANCE RELATED POPUP'S
  /// REMARKS: CREATING ALL IN ONE (attendancePopup) POPUP WIDGET
  /// VERSION: 1.0.0+8
  // static Future<void> pointsTransferSuccess(BuildContext context) async {
  //   await showDialog<void>(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return Padding(
  //         padding: EdgeInsets.only(left: 25.w, right: 25.w),
  //         child: Column(
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           crossAxisAlignment: CrossAxisAlignment.end,
  //           children: [
  //             GestureDetector(
  //               onTap: () {
  //                 Navigator.of(context).pop();
  //               },
  //               // ignore: avoid_unnecessary_containers
  //               child: Container(
  //                   child: Icon(Icons.close, size: 25.w, color: Colors.white)),
  //             ),
  //             ClipRRect(
  //               borderRadius: const BorderRadius.only(
  //                 topLeft: Radius.circular(25),
  //                 bottomLeft: Radius.circular(25),
  //                 bottomRight: Radius.circular(25),
  //               ),
  //               child: ClipRect(
  //                 child: BackdropFilter(
  //                     filter: ImageFilter.blur(sigmaX: 35.0, sigmaY: 35.0),
  //                     child: Container(
  //                         width: double.infinity,
  //                         decoration: BoxDecoration(
  //                           color: const Color.fromARGB(193, 87, 87, 87)
  //                               .withValues(alpha: 0.3),
  //                           border: Border.all(
  //                             color: ThemeColors.primaryColor,
  //                             width: 3.0,
  //                           ),
  //                           borderRadius: const BorderRadius.only(
  //                             topLeft: Radius.circular(25),
  //                             bottomLeft: Radius.circular(25),
  //                             bottomRight: Radius.circular(25),
  //                           ),
  //                         ),
  //                         child: PointTransfer())),
  //               ),
  //             ),
  //             Container(
  //               height: 30.w,
  //             )
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }

  /// CREATED BY: SIVAKUMAR CHIDAMBARAM
  /// DATE: 16-JUN-2023 12.40 PM IST
  /// PURPOSE: Share link popup with themed form design
  /// REMARKS: Clean form-based share popup
  /// VERSION: 2.0.0
  static Future<void> shareLink(BuildContext context, String itemType,
      String transId, String title) async {
    // Use the new full-screen modal method from SharedLink
    return SharedLink.show(
      context,
      itemType: itemType,
      transId: transId,
      title: title,
    );
  }

  /// CREATED BY: SIVAKUMAR CHIDAMBARAM
  /// DATE: 16-JUN-2023 12.40 PM IST
  /// PURPOSE: TO USE ATTENDANCE RELATED POPUP'S
  /// REMARKS: CREATING ALL IN ONE (attendancePopup) POPUP WIDGET
  /// VERSION: 1.0.0+8
  static Future<void> sendAppLink(BuildContext context,
      {VoidCallback? onFullyDone}) async {
    // Use the new full-screen modal method from SendAppLink
    return SendAppLink.show(context, onFullyDone: onFullyDone);
  }

  /// CREATED BY: SIVAKUMAR CHIDAMBARAM
  /// DATE: 16-JUN-2023 12.40 PM IST
  /// PURPOSE: TO USE ATTENDANCE RELATED POPUP'S
  /// REMARKS: CREATING ALL IN ONE (attendancePopup) POPUP WIDGET
  /// VERSION: 1.0.0+8
  static Future<void> invalidPopUp(BuildContext context,
      {required content, required buttonName, Function()? fun}) async {
    await GlobalController.withQrProfileHiddenDuring(() async {
      await showDialog<void>(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          return PopScope(
            canPop: false,
            child: Padding(
              padding: const EdgeInsets.only(left: 15, right: 15),
              // ignore: avoid_unnecessary_containers
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                      // height: 300.h,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                            topRight: Radius.circular(25),
                            topLeft: Radius.circular(25),
                            bottomLeft: Radius.circular(25),
                            bottomRight: Radius.circular(25)), //here
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 50, bottom: 30),
                            child: svgPicture(
                              assetPath: '${popupAssetImage}invalid-icon.svg',
                              height: 46.h,
                              color: ThemeColors.white,

                              // width: 56,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(
                                top: 0, left: 40, right: 40, bottom: 40),
                            child: Text(
                              content,
                              textScaler: const TextScaler.linear(1.0),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontFamily: Constant.fontFamily,
                                  fontSize: 14.0,
                                  color: ThemeColors.secondaryColor),
                              maxLines: 2,
                            ),
                          ),
                          SizedBox(
                            height: 28.h,
                            width: 75.h,
                            child: ElevatedButton(
                                onPressed: fun ??
                                    () {
                                      Navigator.pop(context);
                                    },
                                style: ButtonStyle(
                                    shadowColor:
                                        const WidgetStatePropertyAll<Color>(
                                            Color.fromARGB(0, 255, 255, 255)),
                                    backgroundColor:
                                        WidgetStatePropertyAll<Color>(
                                            ThemeColors.secondaryColor),
                                    shape: WidgetStatePropertyAll(
                                        RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(40.0),
                                    ))),
                                child: Text(
                                  buttonName,
                                  textScaler: const TextScaler.linear(1.0),
                                  style: const TextStyle(
                                      fontFamily: Constant.fontFamily,
                                      fontVariations: const [
                                        FontVariation('wght', 700)
                                      ],
                                      color: ThemeColors.textColor),
                                )),
                          ),
                          SizedBox(
                            height: 30.h,
                          )
                        ],
                      )),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  static Future<void> iosStylePopup(
      BuildContext context, String title, String content,
      {Function()? ok}) async {
    if (!context.mounted) return; //RX_TESTING
    if (GlobalController.showPopup) {
      Navigator.of(context, rootNavigator: true).pop();
      await Future.delayed(const Duration(milliseconds: 700));
      GlobalController.showPopup = false;
    }

    if (!context.mounted) return; //RX_TESTING
    if (!GlobalController.showPopup) {
      GlobalController.showPopup = true;
      await GlobalController.withQrProfileHiddenDuring(() async {
        await showDialog(
          barrierDismissible: true,
          useRootNavigator:
              true, // Changed to true for proper navigation hierarchy
          // barrierColor: ThemeColors.popupBackgroundColor,
          context: context,
          builder: (dialogContext) {
            iosStylePopupContext = dialogContext;
            return PopScope(
              canPop: true, // Changed to true to allow dialog dismissal
              child: CupertinoAlertDialog(
                title: Column(
                  children: <Widget>[
                    Text(
                      title,
                      textScaler: const TextScaler.linear(1.0),
                    ),
                  ],
                ),
                content: Text(
                  content,
                  textScaler: const TextScaler.linear(1.0),
                ),
                actions: <Widget>[
                  CupertinoDialogAction(
                    onPressed: () {
                      // First close the dialog
                      if (dialogContext.mounted) {
                        Navigator.of(dialogContext).pop();
                      }
                      GlobalController.showPopup = false;
                      // Then execute custom callback if provided
                      if (ok != null) {
                        ok();
                      }
                    },
                    child: const Text(
                      "OK",
                      textScaler: TextScaler.linear(1.0),
                      style: TextStyle(
                          color: Color.fromARGB(255, 10, 127, 251),
                          fontVariations: const [FontVariation('wght', 700)]),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      });

      GlobalController.showPopup = false;
    }
  }

  /// CREATED BY: SIVAKUMAR CHIDAMBARAM
  /// DATE: 16-JUN-2023 12.40 PM IST
  /// PURPOSE: TO USE ATTENDANCE RELATED POPUP'S
  /// REMARKS: CREATING ALL IN ONE (attendancePopup) POPUP WIDGET
  /// VERSION: 1.0.0+8
  static Future<void> notificationPermission(BuildContext context,
      {required String title, Function()? allow, Function()? notNow}) async {
    await GlobalController.withQrProfileHiddenDuring(() async {
      await showDialog<void>(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          notificationPermissionPopupContext = context;
          return _NotificationPermissionPopup(
            value: '1',
            title: title,
            valueLabel1: 'Notifications may include alerts,',
            valueLabel2: 'sounds and icon badges.',
            valueLabel3: 'These can be configured in Settings.',
            iconType: 'game',
            svgPath: AppAssets.iconNotificationPermission,
            onClose: notNow ?? () => Navigator.of(context).pop(),
            onAction: allow,
            actionText: 'Allow',
          );
        },
      );
    });
  }

  static Future<void> locationPermission(BuildContext context,
      {Function()? allow, Function()? notNow}) async {
    await GlobalController.withQrProfileHiddenDuring(() async {
      await showDialog(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          return PopScope(
            canPop: false,
            child: Padding(
                padding: EdgeInsets.only(left: 15.w, right: 15.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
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
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: ThemeColors.primaryColor
                                  .withValues(alpha: 0.05),
                              border: Border.all(
                                color: ThemeColors.borderColor,
                                width: 3.0,
                              ),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(25),
                                bottomLeft: Radius.circular(25),
                                bottomRight: Radius.circular(25),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 35.w),
                                  child: svgPicture(
                                    assetPath: PopupAsset.location,
                                    color: Colors.white,
                                    height: 90.w,
                                    width: 90.w,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(
                                      // top: 30.w,
                                      bottom: 20.w,
                                      left: 20.w,
                                      right: 20.w),
                                  child: Text(
                                    'Your current location will be used for offering you exclusive offers, discounts and member promotions via our App through all our locations',
                                    textAlign: TextAlign.center,
                                    textScaler: const TextScaler.linear(1.0),
                                    style: TextStyle(
                                      fontFamily: Constant.fontFamily,
                                      decoration: TextDecoration.none,
                                      fontSize: 15.sp,
                                      fontVariations: const [
                                        FontVariation('wght', 300)
                                      ],
                                      color: const Color.fromARGB(
                                          255, 255, 255, 255),
                                    ),
                                    maxLines: 4,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 30.w),
                                  child: SizedBox(
                                    width: 90.w,
                                    child: ElevatedButton(
                                      onPressed: allow,
                                      style: ButtonStyle(
                                        backgroundColor:
                                            WidgetStateProperty.all<Color>(
                                                ThemeColors.secondaryColor),
                                        shape: WidgetStateProperty.all(
                                          RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(18.0),
                                          ),
                                        ),
                                      ),
                                      child: const Text(
                                        'ALLOW',
                                        textScaler: TextScaler.linear(1.0),
                                        style: TextStyle(
                                          fontFamily: Constant.fontFamily,
                                          fontVariations: const [
                                            FontVariation('wght', 700)
                                          ],
                                          fontSize: 14,
                                          color: ThemeColors.textColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(bottom: 30.w),
                                  child: SizedBox(
                                    width: 90.w,
                                    child: TextButton(
                                      style: ButtonStyle(
                                        shape: WidgetStateProperty.all(
                                          RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(18.0),
                                          ),
                                        ),
                                        overlayColor: WidgetStateProperty.all(
                                          const Color.fromARGB(
                                              30, 242, 206, 46),
                                        ),
                                      ),
                                      onPressed: notNow,
                                      // () {
                                      //   RXP2AppSpecific
                                      //       .setSharedPreferencesBoolForKey(
                                      //           'locationPermission', true);
                                      //   RXP2AppSpecific
                                      //       .setSharedPreferencesBoolForKey(
                                      //           'location', true);

                                      //   Navigator.pop(context);
                                      // },
                                      child: const Text(
                                        'NOT NOW',
                                        textScaler: TextScaler.linear(1.0),
                                        style: TextStyle(
                                          fontFamily: Constant.fontFamily,
                                          decoration: TextDecoration.underline,
                                          fontVariations: const [
                                            FontVariation('wght', 300)
                                          ],
                                          fontSize: 14,
                                          color: ThemeColors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 23.w,
                    ),
                  ],
                )),
          );
        },
      );
    });
  }

  /// CREATED BY: SIVAKUMAR CHIDAMBARAM
  /// DATE: 16-JUN-2023 12.40 PM IST
  /// PURPOSE: TO USE ATTENDANCE RELATED POPUP'S
  /// REMARKS: CREATING ALL IN ONE (attendancePopup) POPUP WIDGET
  /// VERSION: 1.0.0+8
/*   static Future<void> bluetoothPermission(BuildContext context) async {
    // ignore: unused_local_variable
    bool isPlaying = true;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PopScope(
          canPop: false,
          child: Padding(
            padding: EdgeInsets.only(left: 15.w, right: 15.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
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
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: ThemeColors.primaryColor.withValues(alpha: 0.05),
                          border: Border.all(
                            color: ThemeColors.primaryColor,
                            width: 3.0,
                          ),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(25),
                            bottomLeft: Radius.circular(25),
                            bottomRight: Radius.circular(25),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 35.w),
                              child: SvgPicture.asset(
                                PopupAsset.bluetooth,
                                color: ThemeColors.primaryColor,
                                height: 90.w,
                                width: 90.w,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(
                                  // top: 30.w,
                                  bottom: 20.w,
                                  left: 20.w,
                                  right: 20.w),
                              child: Text(textScaler: const TextScaler.linear(1.0),
                                'Bluetooth is used to provide you with location based offers and information so you can have the best experience with us.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontFamily: Constant.fontFamily,
                                    decoration: TextDecoration.none,
                                    fontSize: 15.sp,
                                    fontVariations: const [FontVariation('wght', 300)],
                                    color: const Color.fromARGB(
                                        255, 255, 255, 255)),
                                maxLines: 4,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: 30.w),
                              child: SizedBox(
                                width: 90.w,
                                child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    style: ButtonStyle(
                                        backgroundColor:
                                            MaterialStateProperty.all<Color>(
                                                ThemeColors.primaryColor),
                                        shape: MaterialStateProperty.all(
                                            RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(18.0),
                                        ))),
                                    child: const Text(textScaler: const TextScaler.linear(1.0),
                                      'ALLOW',
                                      style: TextStyle(
                                          fontFamily: Constant.fontFamily,
                                          fontVariations: const [FontVariation('wght', 700)],
                                          fontSize: 14,
                                          color: ThemeColors.white),
                                    )),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(bottom: 30.w),
                              child: SizedBox(
                                width: 90.w,
                                child: TextButton(
                                    style: ButtonStyle(
                                      shape: MaterialStateProperty.all(
                                          RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(18.0),
                                      )),
                                      overlayColor: MaterialStateProperty.all(
                                          const Color.fromARGB(
                                              30, 242, 206, 46)),
                                    ),
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: const Text(textScaler: const TextScaler.linear(1.0),
                                      'NOT NOW',
                                      style: TextStyle(
                                          fontFamily: Constant.fontFamily,
                                          decoration: TextDecoration.underline,
                                          fontVariations: const [FontVariation('wght', 300)],
                                          fontSize: 14,
                                          color: ThemeColors.white),
                                    )),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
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
  } */

  static void showLoadingDialog(BuildContext context) {
    showDialog(
      barrierColor: Colors.white,
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PopScope(
          canPop: false,
          child: BaseScaffold(
            backgroundColor: ThemeColors.primaryColor,
            body: Container(
              color: ThemeColors.primaryColor,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    height: 150.w,
                    width: 150.w,
                    decoration: BoxDecoration(
                        color: ThemeColors.primaryColor,
                        image: const DecorationImage(
                            image: AssetImage(BrandingAssets.blackPlaceholder),
                            fit: BoxFit.fitWidth)),
                  ),
                  BaseScaffold(
                    backgroundColor:
                        Colors.transparent, // Set the background color to black
                    body:
                        // Container(
                        //   width: 200, // Adjust the width as needed
                        //   height: 100, // Fixed height of the container
                        //   decoration: BoxDecoration(
                        //     color: Colors.white,
                        //     borderRadius: BorderRadius.circular(10),
                        //   ),
                        //   child: Column(
                        //     mainAxisSize: MainAxisSize.min,
                        //     mainAxisAlignment: MainAxisAlignment.center,
                        //     children: <Widget>[
                        Center(
                            child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Platform.isAndroid
                            ? const CircularProgressIndicator(
                                backgroundColor: Color.fromARGB(42, 0, 0, 0),
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.black),
                              )
                            : const CupertinoActivityIndicator(
                                radius: 14,
                                color: Colors.white,
                              ),
                      ],
                    )),
                  ),
                ],
              ), // Loading indicator
              //           const SizedBox(height: 10),
              //           Text(textScaler: const TextScaler.linear(1.0),
              //             message,
              //             style: const TextStyle(
              // fontFamily: Constant.fontFamily,color: Colors.black),
              //           ),
              //         ],
              //       ),
              //    ),
            ),
          ),
        );
      },
    );
  }

  static void showonlyLoadingDialog(BuildContext context) {
    showDialog(
      barrierColor: const Color.fromARGB(19, 0, 0, 0),
      context: context,
      useSafeArea: false,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PopScope(
            canPop: false,
            child: BaseScaffold(
              backgroundColor: Colors.transparent,
              body: Center(
                  child: Stack(
                alignment: Alignment.center,
                children: [
                  const Opacity(
                    opacity: 0.5,
                    child:
                        ModalBarrier(dismissible: false, color: Colors.black),
                  ),
                  Platform.isAndroid
                      ? const CircularProgressIndicator(
                          backgroundColor: Color.fromARGB(42, 255, 255, 255),
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        )
                      : const CupertinoActivityIndicator(
                          radius: 14,
                          color: Colors.white,
                        ),
                ],
              )),
            ));
      },
    );
  }

  /// PURPOSE: Share link success popup with themed design
  /// VERSION: 2.0.0
  static Future<void> shareLinkSuccess(BuildContext context, String firstName,
      String title, String lastName) async {
    // Use the new full-screen modal method from ShareLinkSuccess
    return ShareLinkSuccess.show(
      context,
      fName: firstName,
      lName: lastName,
      title: title,
    );
  }

  static Future<void> sendAppLinkSuccess(
      BuildContext context, String title, String mobile) async {
    // Use the new full-screen modal method from SendAppLinkSuccessMessage
    return SendAppLinkSuccessMessage.show(
      context,
      title: title,
      mobile: mobile,
    );
  }

  /// CREATED BY: UTHAI
  /// DATE: 10-MAY-2024 09.40 AM IST
  /// PURPOSE: TO SHOW BLUETOOTH POPUP
  /// VERSION: 1.3.0+42
  static Future<void> bluetoothPermission(BuildContext context,
      {Function()? allow, Function()? notNow}) async {
    // ignore: unused_local_variable
    bool isPlaying = true;

    await GlobalController.withQrProfileHiddenDuring(() async {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return PopScope(
            canPop: false,
            child: Padding(
              padding: EdgeInsets.only(left: 15.w, right: 15.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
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
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: ThemeColors.primaryColor
                                .withValues(alpha: 0.05),
                            border: Border.all(
                              color: ThemeColors.borderColor,
                              width: 3.0,
                            ),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(25),
                              bottomLeft: Radius.circular(25),
                              bottomRight: Radius.circular(25),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 35.w),
                                child: svgPicture(
                                  assetPath: PopupAsset.bluetooth,
                                  color: ThemeColors.white,
                                  height: 90.w,
                                  width: 90.w,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(
                                    // top: 30.w,
                                    bottom: 20.w,
                                    left: 20.w,
                                    right: 20.w),
                                child: Text(
                                  'Bluetooth is used to provide you with location based offers and information so you can have the best experience with us.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontFamily: Constant.fontFamily,
                                      decoration: TextDecoration.none,
                                      fontSize: 15.sp,
                                      fontVariations: const [
                                        FontVariation('wght', 300)
                                      ],
                                      color: const Color.fromARGB(
                                          255, 255, 255, 255)),
                                  maxLines: 4,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: 30.w),
                                child: SizedBox(
                                  width: 90.w,
                                  child: ElevatedButton(
                                      onPressed: allow,
                                      style: ButtonStyle(
                                        backgroundColor:
                                            WidgetStateProperty.all<Color>(
                                                ThemeColors.secondaryColor),
                                        shape: WidgetStateProperty.all(
                                          RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(18.0),
                                          ),
                                        ),
                                      ),
                                      child: const Text(
                                        'ALLOW',
                                        style: TextStyle(
                                            fontFamily: Constant.fontFamily,
                                            fontVariations: const [
                                              FontVariation('wght', 700)
                                            ],
                                            fontSize: 14,
                                            color: ThemeColors.textColor),
                                      )),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(bottom: 30.w),
                                child: SizedBox(
                                  width: 90.w,
                                  child: TextButton(
                                      style: ButtonStyle(
                                        shape: WidgetStateProperty.all(
                                            RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(18.0),
                                        )),
                                        overlayColor: WidgetStateProperty.all(
                                            const Color.fromARGB(
                                                30, 242, 206, 46)),
                                      ),
                                      onPressed: notNow,
                                      child: const Text(
                                        'NOT NOW',
                                        style: TextStyle(
                                            fontFamily: Constant.fontFamily,
                                            decoration:
                                                TextDecoration.underline,
                                            fontVariations: const [
                                              FontVariation('wght', 300)
                                            ],
                                            fontSize: 14,
                                            color: ThemeColors.white),
                                      )),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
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
    });
  }
}

String handleNewLine(String inString) {
  var selectedParts = inString.toString().replaceAll('|', ' \n ');

  return selectedParts; // Return properly formatted text
}

// ============================================================================
// THEMED POPUP WIDGETS - New UI styled popups
// ============================================================================

/// Helper function to check if URL is valid for image loading
bool _isValidImageUrl(String? url) {
  return url != null &&
      url.isNotEmpty &&
      url != 'null' &&
      (url.startsWith('http://') || url.startsWith('https://'));
}

/// Helper widget to build popup image with theme logo fallback
Widget _buildPopupImage({
  required String? imageUrl,
  required double width,
  required double height,
  double borderRadius = 10,
  Color? borderColor,
  double borderWidth = 1,
}) {
  final hasValidUrl = _isValidImageUrl(imageUrl);

  return Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      border: borderColor != null
          ? Border.all(color: borderColor, width: borderWidth)
          : null,
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius - borderWidth),
      child: hasValidUrl
          ? FadeInImage(
              placeholder: AssetImage(
                AppColors.logoPath ??
                    AppColors.splashLogoPath ??
                    AppColors.defaultLogoPath,
              ),
              image: NetworkImage(imageUrl!),
              fit: BoxFit.cover,
              imageErrorBuilder: (context, error, stackTrace) {
                return _buildLogoFallback();
              },
            )
          : _buildLogoFallback(),
    ),
  );
}

/// Build theme logo fallback for popups
Widget _buildLogoFallback() {
  return Container(
    color: AppColors.surfaceVariant,
    padding: const EdgeInsets.all(16),
    child: Center(
      child: Image.asset(
        AppColors.logoPath ??
            AppColors.splashLogoPath ??
            AppColors.defaultLogoPath,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => Icon(
          Icons.card_giftcard,
          size: 48,
          color: AppColors.primary,
        ),
      ),
    ),
  );
}

/// Themed Ticket Success Popup - matches new UI style with centered image
class _ThemedTicketSuccessPopup extends StatelessWidget {
  const _ThemedTicketSuccessPopup({
    required this.title,
    required this.imageUrl,
    required this.content,
    required this.onClose,
    this.onAction,
    this.actionText = 'Go to MyWallet',
  });

  final String title;
  final String imageUrl;
  final String content;
  final VoidCallback onClose;
  final VoidCallback? onAction;
  final String actionText;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),
                // Title
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 48,
                      0), // Right padding accounts for close button (32px + 8px margin + 8px buffer = 48px)
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: Constant.fontFamily,
                      fontVariations: const [FontVariation('wght', 700)],
                      fontSize: 20,
                      color: AppColors.textPrimary,
                      decoration: TextDecoration.none,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 8),
                // Content
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    content,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: Constant.fontFamily,
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontVariations: const [FontVariation('wght', 400)],
                      decoration: TextDecoration.none,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 16),
                // Centered image with theme logo fallback
                _buildPopupImage(
                  imageUrl: imageUrl,
                  width: 160,
                  height: 160,
                  borderRadius: 10,
                  borderColor: AppColors.textPrimary.withValues(alpha: 0.2),
                  borderWidth: 1,
                ),
                const SizedBox(height: 20),
                // Action button
                if (onAction != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: onAction,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors
                              .textOnPrimary, // Use textOnPrimary for proper contrast on blue button
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          actionText,
                          style: const TextStyle(
                            fontFamily: Constant.fontFamily,
                            fontVariations: [FontVariation('wght', 600)],
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Close button
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onClose,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.textPrimary.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Themed Ticket With QR Popup - matches new UI style
/// Screen capture is disabled while this popup is visible
class _ThemedTicketWithQrPopup extends StatefulWidget {
  const _ThemedTicketWithQrPopup({
    required this.qrData,
    required this.content,
    required this.imageUrl,
    required this.ticketCount,
  });

  final String qrData;
  final String content;
  final String imageUrl;
  final String ticketCount;

  @override
  State<_ThemedTicketWithQrPopup> createState() =>
      _ThemedTicketWithQrPopupState();
}

class _ThemedTicketWithQrPopupState extends State<_ThemedTicketWithQrPopup> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 60),
                // Title
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      24, 0, 48, 0), // Right padding accounts for close button
                  child: Text(
                    'Scan QR to Redeem',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: Constant.fontFamily,
                      fontVariations: const [FontVariation('wght', 700)],
                      fontSize: 20,
                      color: AppColors.textPrimary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Instruction
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    widget.content,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: Constant.fontFamily,
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontVariations: const [FontVariation('wght', 400)],
                      decoration: TextDecoration.none,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 16),
                // QR Code
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ZxingQrImage(
                    data: widget.qrData,
                    size: 160,
                    eccLevel: EccLevel.high,
                  ),
                ),
                const SizedBox(height: 16),
                // Ticket count
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.textPrimary.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      widget.ticketCount,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: Constant.fontFamily,
                        fontVariations: const [FontVariation('wght', 600)],
                        fontSize: 16,
                        color: AppColors.textPrimary,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Image in primary-bordered frame with theme logo fallback
          Positioned(
            top: -50,
            left: 0,
            right: 0,
            child: Center(
              child: _buildPopupImage(
                imageUrl: widget.imageUrl,
                width: 100,
                height: 100,
                borderRadius: 10,
                borderColor: AppColors.primary,
                borderWidth: 2,
              ),
            ),
          ),
          // Close button
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.textPrimary.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Themed Game Success Popup - compact design with gold icons or SVG
/// Matches new UI popup standards: borderRadius 10, fontSize 20/14/13
/// All text content is dynamic for flexibility
/// Supports both Material icons and SVG images
class _ThemedGameSuccessPopup extends StatefulWidget {
  const _ThemedGameSuccessPopup({
    required this.title,
    required this.value,
    required this.valueLabel,
    required this.iconType,
    required this.onClose,
    this.preValueText, // e.g., "You've Won"
    this.subtitle, // e.g., "In Lucky Draw Game"
    this.onAction,
    this.actionText = 'Go to MyWallet',
    this.svgPath, // Optional SVG path to use instead of icon
  });

  final String title; // e.g., "Congratulations! 🎉" or "Hi, John"
  final String? preValueText; // e.g., "You've Won" or "You've earned"
  final String value; // e.g., "3" (the count)
  final String valueLabel; // e.g., "Ticket(s)" or "Point(s)"
  final String? subtitle; // e.g., "In Lucky Draw Game"
  final String iconType; // 'ticket', 'points', 'game'
  final VoidCallback onClose;
  final VoidCallback? onAction;
  final String actionText; // e.g., "Go to MyWallet"
  final String? svgPath; // Optional SVG asset path or URL

  @override
  State<_ThemedGameSuccessPopup> createState() =>
      _ThemedGameSuccessPopupState();
}

class _ThemedGameSuccessPopupState extends State<_ThemedGameSuccessPopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _rotateAnimation = Tween<double>(begin: -0.1, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),

                // === TOP SECTION: Title ===
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: Constant.fontFamily,
                      fontVariations: const [FontVariation('wght', 700)],
                      fontSize: 20,
                      color: AppColors.textPrimary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // === MIDDLE SECTION: Icon in white circle + Value below ===
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleAnimation.value,
                      child: Transform.rotate(
                        angle: _rotateAnimation.value,
                        child: child,
                      ),
                    );
                  },
                  child: _buildIconInCircle(),
                ),
                const SizedBox(height: 16),
                // Pre-value text (e.g., "You've Won")
                if (widget.preValueText != null &&
                    widget.preValueText!.isNotEmpty) ...[
                  Text(
                    widget.preValueText!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: Constant.fontFamily,
                      fontVariations: const [FontVariation('wght', 500)],
                      fontSize: 16,
                      color: AppColors.textPrimary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                // Value (the number)
                Text(
                  widget.value,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: Constant.fontFamily,
                    fontVariations: const [FontVariation('wght', 700)],
                    fontSize: 28,
                    color: AppColors.textPrimary,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 2),
                // Value label (e.g., "Ticket(s)")
                Text(
                  widget.valueLabel,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: Constant.fontFamily,
                    fontVariations: const [FontVariation('wght', 500)],
                    fontSize: 16,
                    color: AppColors.textPrimary,
                    decoration: TextDecoration.none,
                  ),
                ),
                // Subtitle (e.g., "In Lucky Draw Game")
                if (widget.subtitle != null && widget.subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    widget.subtitle!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: Constant.fontFamily,
                      fontVariations: const [FontVariation('wght', 400)],
                      fontSize: 14,
                      color: AppColors.textPrimary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],

                // === BOTTOM SECTION: Action Button ===
                if (widget.onAction != null) ...[
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: widget.onAction,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.surface,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          widget.actionText,
                          style: const TextStyle(
                            fontFamily: Constant.fontFamily,
                            fontVariations: [FontVariation('wght', 600)],
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ] else
                  const SizedBox(height: 20),
              ],
            ),
          ),
          // Close button (matches new UI: 32x32 white background)
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onClose,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.textPrimary.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconInCircle() {
    // White circle with gold/primary icon or SVG inside
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [
              AppColors.primaryLight,
              AppColors.primary,
              AppColors.primaryLight
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: _buildIconContent(),
        ),
      ),
    );
  }

  /// Builds either SVG or Material icon based on svgPath parameter
  ///
  /// Usage:
  /// With Material icon (default):
  ///   _ThemedGameSuccessPopup(
  ///     title: 'Congratulations!',
  ///     value: '3',
  ///     valueLabel: 'Tickets',
  ///     iconType: 'ticket',
  ///     onClose: () => Navigator.pop(context),
  ///   )
  ///
  /// With SVG icon:
  ///   _ThemedGameSuccessPopup(
  ///     title: 'Congratulations!',
  ///     value: '3',
  ///     valueLabel: 'Tickets',
  ///     iconType: 'ticket',
  ///     svgPath: 'assets/images/icons/header/custom_icon.svg',
  ///     onClose: () => Navigator.pop(context),
  ///   )
  Widget _buildIconContent() {
    // If SVG path is provided, render SVG
    if (widget.svgPath != null && widget.svgPath!.isNotEmpty) {
      return _buildSvgIcon();
    }
    // Otherwise, render Material icon
    return _buildMaterialIcon();
  }

  Widget _buildSvgIcon() {
    final svgPath = widget.svgPath!;
    return SizedBox(
      width: 40,
      height: 40,
      child: SvgPicture.asset(
        svgPath,
        fit: BoxFit.contain,
        colorFilter: const ColorFilter.mode(
          Colors.white,
          BlendMode.srcIn,
        ),
        semanticsLabel: 'Icon',
      ),
    );
  }

  Widget _buildMaterialIcon() {
    IconData iconData;
    switch (widget.iconType) {
      case 'ticket':
        iconData = Icons.confirmation_number_outlined;
        break;
      case 'points':
        iconData = Icons.star_outline_rounded;
        break;
      case 'game':
        iconData = Icons.sports_esports_outlined;
        break;
      default:
        iconData = Icons.card_giftcard_outlined;
    }
    return Icon(
      iconData,
      size: 40,
      color: Colors.white, // This gets masked by the shader
    );
  }
}

class _NotificationPermissionPopup extends StatefulWidget {
  const _NotificationPermissionPopup({
    required this.title,
    required this.value,
    required this.valueLabel1,
    required this.valueLabel2,
    required this.valueLabel3,
    required this.iconType,
    required this.onClose,
    this.cancelText,
    this.onAction,
    this.actionText = 'Go to MyWallet',
    this.svgPath, // Optional SVG path to use instead of icon
  });

  final String title; // e.g., "Congratulations! 🎉" or "Hi, John"
  final String value; // e.g., "3" (the count)
  final String valueLabel1; // e.g., "Ticket(s)" or "Point(s)"
  final String valueLabel2; // e.g., "Ticket(s)" or "Point(s)"
  final String valueLabel3; // e.g., "Ticket(s)" or "Point(s)"
  final String iconType; // 'ticket', 'points', 'game'
  final VoidCallback onClose;
  final String? cancelText; // e.g., "Not Now"
  final VoidCallback? onAction;
  final String actionText; // e.g., "Go to MyWallet"
  final String? svgPath; // Optional SVG asset path or URL

  @override
  State<_NotificationPermissionPopup> createState() =>
      _NotificationPermissionPopupState();
}

class _NotificationPermissionPopupState
    extends State<_NotificationPermissionPopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _rotateAnimation = Tween<double>(begin: -0.1, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),

                // === TOP SECTION: Title ===
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: Constant.fontFamily,
                      fontVariations: const [FontVariation('wght', 700)],
                      fontSize: 20,
                      color: AppColors.textPrimary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // === MIDDLE SECTION: Icon in white circle + Value below ===
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleAnimation.value,
                      child: Transform.rotate(
                        angle: _rotateAnimation.value,
                        child: child,
                      ),
                    );
                  },
                  child: _buildIconInCircle(),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.valueLabel1,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: Constant.fontFamily,
                    fontVariations: const [FontVariation('wght', 500)],
                    fontSize: 16,
                    color: AppColors.textPrimary,
                    decoration: TextDecoration.none,
                  ),
                ),
                Text(
                  widget.valueLabel2,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: Constant.fontFamily,
                    fontVariations: const [FontVariation('wght', 500)],
                    fontSize: 16,
                    color: AppColors.textPrimary,
                    decoration: TextDecoration.none,
                  ),
                ),
                Text(
                  widget.valueLabel3,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: Constant.fontFamily,
                    fontVariations: const [FontVariation('wght', 500)],
                    fontSize: 16,
                    color: AppColors.textPrimary,
                    decoration: TextDecoration.none,
                  ),
                ),
                // Subtitle (e.g., "In Lucky Draw Game")
                const SizedBox(height: 20),
                // === BOTTOM SECTION: Action Button ===

                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: widget.onAction,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.surface,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        widget.actionText,
                        style: const TextStyle(
                          fontFamily: Constant.fontFamily,
                          fontVariations: [FontVariation('wght', 600)],
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: widget.onAction,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        foregroundColor: AppColors.textOnPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        side: BorderSide(
                          color: AppColors.primary, // border color
                          width: 1.5, // border thickness
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        widget.cancelText ?? 'Not Now',
                        style: TextStyle(
                          fontFamily: Constant.fontFamily,
                          fontVariations: [FontVariation('wght', 600)],
                          fontSize: 16,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Close button (matches new UI: 32x32 white background)
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onClose,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.textPrimary.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconInCircle() {
    // White circle with gold/primary icon or SVG inside
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [
              AppColors.primaryLight,
              AppColors.primary,
              AppColors.primaryLight
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: _buildIconContent(),
        ),
      ),
    );
  }

  /// Builds either SVG or Material icon based on svgPath parameter
  ///
  /// Usage:
  /// With Material icon (default):
  ///   _ThemedGameSuccessPopup(
  ///     title: 'Congratulations!',
  ///     value: '3',
  ///     valueLabel: 'Tickets',
  ///     iconType: 'ticket',
  ///     onClose: () => Navigator.pop(context),
  ///   )
  ///
  /// With SVG icon:
  ///   _ThemedGameSuccessPopup(
  ///     title: 'Congratulations!',
  ///     value: '3',
  ///     valueLabel: 'Tickets',
  ///     iconType: 'ticket',
  ///     svgPath: 'assets/images/icons/header/custom_icon.svg',
  ///     onClose: () => Navigator.pop(context),
  ///   )
  Widget _buildIconContent() {
    // If SVG path is provided, render SVG
    if (widget.svgPath != null && widget.svgPath!.isNotEmpty) {
      return _buildSvgIcon();
    }
    // Otherwise, render Material icon
    return _buildMaterialIcon();
  }

  Widget _buildSvgIcon() {
    final svgPath = widget.svgPath!;
    return SizedBox(
      width: 40,
      height: 40,
      child: SvgPicture.asset(
        svgPath,
        fit: BoxFit.contain,
        colorFilter: const ColorFilter.mode(
          Colors.white,
          BlendMode.srcIn,
        ),
        semanticsLabel: 'Icon',
      ),
    );
  }

  Widget _buildMaterialIcon() {
    IconData iconData;
    switch (widget.iconType) {
      case 'ticket':
        iconData = Icons.confirmation_number_outlined;
        break;
      case 'points':
        iconData = Icons.star_outline_rounded;
        break;
      case 'game':
        iconData = Icons.sports_esports_outlined;
        break;
      default:
        iconData = Icons.card_giftcard_outlined;
    }
    return Icon(
      iconData,
      size: 40,
      color: Colors.white, // This gets masked by the shader
    );
  }
}

/// Themed Game Failure Popup - compact with encouraging message
/// Matches new UI popup standards: borderRadius 10, fontSize 20/14/13
/// Supports both Material icons and SVG images
class _ThemedGameFailurePopup extends StatefulWidget {
  const _ThemedGameFailurePopup({
    required this.name,
    required this.message,
    required this.onClose,
    this.svgPath, // Optional SVG path to use instead of icon
  });

  final String name;
  final String message;
  final VoidCallback onClose;
  final String? svgPath; // Optional SVG asset path or URL

  @override
  State<_ThemedGameFailurePopup> createState() =>
      _ThemedGameFailurePopupState();
}

class _ThemedGameFailurePopupState extends State<_ThemedGameFailurePopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),

                // === TOP SECTION: Greeting ===
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    'Hi, ${widget.name}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: Constant.fontFamily,
                      fontVariations: const [FontVariation('wght', 700)],
                      fontSize: 20,
                      color: AppColors.textPrimary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // === MIDDLE SECTION: Icon in white circle ===
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _pulseAnimation.value,
                      child: child,
                    );
                  },
                  child: _buildIconInCircle(),
                ),
                const SizedBox(height: 16),
                // Thanks message (secondary text)
                Text(
                  'Thanks for playing!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: Constant.fontFamily,
                    fontVariations: const [FontVariation('wght', 500)],
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 4),
                // Main message from backend - primary gradient text
                if (widget.message.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryLight],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ).createShader(bounds),
                      child: Text(
                        widget.message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: Constant.fontFamily,
                          fontVariations: const [FontVariation('wght', 700)],
                          fontSize: 16,
                          color: Colors.white,
                          decoration: TextDecoration.none,
                        ),
                        maxLines: 3,
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          // Close button (matches new UI: 32x32 white background)
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onClose,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.textPrimary.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconInCircle() {
    // White circle with gold/primary icon or SVG inside
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [
              AppColors.primaryLight,
              AppColors.primary,
              AppColors.primaryLight
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: _buildIconContent(),
        ),
      ),
    );
  }

  /// Builds either SVG or Material icon based on svgPath parameter
  ///
  /// Usage:
  /// With Material icon (default):
  ///   _ThemedGameFailurePopup(
  ///     name: 'John',
  ///     message: 'Better luck next time',
  ///     onClose: () => Navigator.pop(context),
  ///   )
  ///
  /// With SVG icon:
  ///   _ThemedGameFailurePopup(
  ///     name: 'John',
  ///     message: 'Better luck next time',
  ///     svgPath: 'assets/images/icons/header/game_loss.svg',
  ///     onClose: () => Navigator.pop(context),
  ///   )
  Widget _buildIconContent() {
    // If SVG path is provided, render SVG
    if (widget.svgPath != null && widget.svgPath!.isNotEmpty) {
      return _buildSvgIcon();
    }
    // Otherwise, render Material icon
    return const Icon(
      Icons.autorenew_rounded,
      size: 40,
      color: Colors.white,
    );
  }

  Widget _buildSvgIcon() {
    final svgPath = widget.svgPath!;
    return SizedBox(
      width: 40,
      height: 40,
      child: SvgPicture.asset(
        svgPath,
        fit: BoxFit.contain,
        colorFilter: const ColorFilter.mode(
          Colors.white,
          BlendMode.srcIn,
        ),
        semanticsLabel: 'Icon',
      ),
    );
  }
}

/// Themed Ticket Without QR Popup - matches new UI style
class _ThemedTicketWithoutQrPopup extends StatelessWidget {
  const _ThemedTicketWithoutQrPopup({
    required this.title,
    required this.content,
    required this.imageUrl,
    required this.ticketCount,
  });

  final String title;
  final String content;
  final String imageUrl;
  final String ticketCount;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),
                // Title
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: Constant.fontFamily,
                      fontVariations: const [FontVariation('wght', 700)],
                      fontSize: 20,
                      color: AppColors.textPrimary,
                      decoration: TextDecoration.none,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 8),
                // Content
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    content,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: Constant.fontFamily,
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontVariations: const [FontVariation('wght', 400)],
                      decoration: TextDecoration.none,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 16),
                // Image at center with theme logo fallback
                _buildPopupImage(
                  imageUrl: imageUrl,
                  width: 160,
                  height: 160,
                  borderRadius: 10,
                  borderColor: AppColors.textPrimary.withValues(alpha: 0.2),
                  borderWidth: 1,
                ),
                const SizedBox(height: 16),
                // Ticket count
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.textPrimary.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      ticketCount,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: Constant.fontFamily,
                        fontVariations: const [FontVariation('wght', 600)],
                        fontSize: 16,
                        color: AppColors.textPrimary,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Close button
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.textPrimary.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Modern themed PIN verification popup
/// Matches the new UI design with theme colors
class ThemedPinVerificationPopup extends StatefulWidget {
  final String title;
  final String subtitle;
  final String? imageUrl;
  final int pinLength;
  final Future<bool> Function(String pin) onVerify;
  final VoidCallback? onSuccess;
  final VoidCallback? onCancel;

  const ThemedPinVerificationPopup({
    super.key,
    this.title = 'Enter Your PIN',
    this.subtitle = 'Please enter your 4-digit PIN to continue',
    this.imageUrl,
    this.pinLength = 4,
    required this.onVerify,
    this.onSuccess,
    this.onCancel,
  });

  @override
  State<ThemedPinVerificationPopup> createState() =>
      _ThemedPinVerificationPopupState();
}

class _ThemedPinVerificationPopupState extends State<ThemedPinVerificationPopup>
    with SingleTickerProviderStateMixin {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;
  bool _isLoading = false;
  bool _hasError = false;
  String _errorMessage = '';
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _controllers =
        List.generate(widget.pinLength, (_) => TextEditingController());
    _focusNodes = List.generate(widget.pinLength, (_) => FocusNode());

    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 10)
        .chain(CurveTween(curve: Curves.elasticIn))
        .animate(_shakeController);

    // Auto-focus first input after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[0].requestFocus();
    });
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    _shakeController.dispose();
    super.dispose();
  }

  void _onPinChanged(int index, String value) {
    setState(() {
      _hasError = false;
      _errorMessage = '';
    });

    if (value.isNotEmpty) {
      // Move to next field
      if (index < widget.pinLength - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        // Last digit entered, verify PIN
        _verifyPin();
      }
    }
  }

  void _onKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace) {
      if (_controllers[index].text.isEmpty && index > 0) {
        _focusNodes[index - 1].requestFocus();
        _controllers[index - 1].clear();
      }
    }
  }

  Future<void> _verifyPin() async {
    final pin = _controllers.map((c) => c.text).join();
    if (pin.length != widget.pinLength) return;

    setState(() => _isLoading = true);

    final isValid = await widget.onVerify(pin);

    if (!mounted) return;

    if (isValid) {
      Navigator.of(context).pop(true);
      widget.onSuccess?.call();
    } else {
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = 'Invalid PIN. Please try again.';
        for (var controller in _controllers) {
          controller.clear();
        }
      });
      _focusNodes[0].requestFocus();
      _shakeController.forward().then((_) => _shakeController.reset());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85, // 85% of screen
        ),
        child: SingleChildScrollView(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min, // keep it minimal
                children: [
                  // Header with close button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: 32),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.lock_outline,
                          size: 26,
                          color: AppColors.primary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          widget.onCancel?.call();
                          Navigator.of(context).pop(false);
                        },
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Icon(
                            Icons.close,
                            size: 18,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Title
                  Text(
                    widget.title,
                    style: TextStyle(
                      fontFamily: Constant.fontFamily,
                      fontSize: 18,
                      fontVariations: const [FontVariation('wght', 700)],
                      color: AppColors.textPrimary,
                      decoration: TextDecoration.none,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Subtitle
                  Text(
                    widget.subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: Constant.fontFamily,
                      fontSize: 13,
                      fontVariations: const [FontVariation('wght', 400)],
                      color: AppColors.textSecondary,
                      decoration: TextDecoration.none,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // PIN input
                  if (_isLoading)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.primary),
                      ),
                    )
                  else
                    AnimatedBuilder(
                      animation: _shakeAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(_shakeAnimation.value, 0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(widget.pinLength, (index) {
                              return Container(
                                width: 50,
                                height: 55,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 5),
                                child: KeyboardListener(
                                  focusNode: FocusNode(),
                                  onKeyEvent: (event) =>
                                      _onKeyEvent(index, event),
                                  child: TextField(
                                    controller: _controllers[index],
                                    focusNode: _focusNodes[index],
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    maxLength: 1,
                                    obscureText: true,
                                    style: TextStyle(
                                      fontFamily: Constant.fontFamily,
                                      fontSize: 22,
                                      fontVariations: const [
                                        FontVariation('wght', 700)
                                      ],
                                      color: AppColors.textPrimary,
                                    ),
                                    decoration: InputDecoration(
                                      counterText: '',
                                      filled: true,
                                      fillColor: _hasError
                                          ? Colors.red.withValues(alpha: 0.05)
                                          : AppColors.primary
                                              .withValues(alpha: 0.08),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                          color: _hasError
                                              ? Colors.redAccent
                                              : AppColors.primary
                                                  .withValues(alpha: 0.5),
                                          width: 1.5,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                          color: AppColors.primary,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                    onChanged: (value) =>
                                        _onPinChanged(index, value),
                                  ),
                                ),
                              );
                            }),
                          ),
                        );
                      },
                    ),

                  // Error message
                  if (_hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        _errorMessage,
                        style: TextStyle(
                          fontFamily: Constant.fontFamily,
                          fontSize: 13,
                          fontVariations: const [FontVariation('wght', 500)],
                          color: Colors.redAccent,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  // Widget build(BuildContext context) {
  //   return Dialog(
  //     backgroundColor: Colors.transparent,
  //     insetPadding: const EdgeInsets.symmetric(horizontal: 24),
  //     child: Container(
  //       decoration: BoxDecoration(
  //         color: AppColors.background,
  //         borderRadius: BorderRadius.circular(16),
  //         border: Border.all(
  //           color: AppColors.primary,
  //           width: 1.5,
  //         ),
  //       ),
  //       child: Padding(
  //         padding: const EdgeInsets.all(20),
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             // Header with close button
  //             Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               children: [
  //                 const SizedBox(width: 32),
  //                 // Lock Icon
  //                 Container(
  //                   width: 48,
  //                   height: 48,
  //                   decoration: BoxDecoration(
  //                     color: AppColors.primary.withValues(alpha: 0.15),
  //                     shape: BoxShape.circle,
  //                   ),
  //                   child: Icon(
  //                     Icons.lock_outline,
  //                     size: 26,
  //                     color: AppColors.primary,
  //                   ),
  //                 ),
  //                 GestureDetector(
  //                   onTap: () {
  //                     widget.onCancel?.call();
  //                     Navigator.of(context).pop(false);
  //                   },
  //                   child: Container(
  //                     width: 32,
  //                     height: 32,
  //                     decoration: BoxDecoration(
  //                       color: AppColors.surface,
  //                       shape: BoxShape.circle,
  //                       border: Border.all(
  //                         color: AppColors.primary.withValues(alpha: 0.3),
  //                       ),
  //                     ),
  //                     child: Icon(
  //                       Icons.close,
  //                       size: 18,
  //                       color: AppColors.textPrimary,
  //                     ),
  //                   ),
  //                 ),
  //               ],
  //             ),

  //             const SizedBox(height: 12),

  //             // Title
  //             Text(
  //               widget.title,
  //               style: TextStyle(
  //                 fontFamily: Constant.fontFamily,
  //                 fontSize: 18,
  //                 fontVariations: const [FontVariation('wght', 700)],
  //                 color: AppColors.textPrimary,
  //                 decoration: TextDecoration.none,
  //               ),
  //             ),

  //             const SizedBox(height: 6),

  //             // Subtitle
  //             Text(
  //               widget.subtitle,
  //               textAlign: TextAlign.center,
  //               style: TextStyle(
  //                 fontFamily: Constant.fontFamily,
  //                 fontSize: 13,
  //                 fontVariations: const [FontVariation('wght', 400)],
  //                 color: AppColors.textSecondary,
  //                 decoration: TextDecoration.none,
  //               ),
  //             ),

  //             const SizedBox(height: 20),

  //             // PIN input boxes
  //             if (_isLoading)
  //               Padding(
  //                 padding: const EdgeInsets.symmetric(vertical: 20),
  //                 child: CircularProgressIndicator(
  //                   valueColor:
  //                       AlwaysStoppedAnimation<Color>(AppColors.primary),
  //                 ),
  //               )
  //             else
  //               AnimatedBuilder(
  //                 animation: _shakeAnimation,
  //                 builder: (context, child) {
  //                   return Transform.translate(
  //                     offset: Offset(_shakeAnimation.value, 0),
  //                     child: Row(
  //                       mainAxisAlignment: MainAxisAlignment.center,
  //                       children: List.generate(widget.pinLength, (index) {
  //                         return Container(
  //                           width: 50,
  //                           height: 55,
  //                           margin: const EdgeInsets.symmetric(horizontal: 5),
  //                           child: KeyboardListener(
  //                             focusNode: FocusNode(),
  //                             onKeyEvent: (event) => _onKeyEvent(index, event),
  //                             child: TextField(
  //                               controller: _controllers[index],
  //                               focusNode: _focusNodes[index],
  //                               keyboardType: TextInputType.number,
  //                               textAlign: TextAlign.center,
  //                               maxLength: 1,
  //                               obscureText: true,
  //                               style: TextStyle(
  //                                 fontFamily: Constant.fontFamily,
  //                                 fontSize: 22,
  //                                 fontVariations: const [
  //                                   FontVariation('wght', 700)
  //                                 ],
  //                                 color: AppColors.textPrimary,
  //                               ),
  //                               decoration: InputDecoration(
  //                                 counterText: '',
  //                                 filled: true,
  //                                 fillColor: _hasError
  //                                     ? Colors.red.withValues(alpha: 0.05)
  //                                     : AppColors.primary
  //                                         .withValues(alpha: 0.08),
  //                                 contentPadding:
  //                                     const EdgeInsets.symmetric(vertical: 14),
  //                                 enabledBorder: OutlineInputBorder(
  //                                   borderRadius: BorderRadius.circular(10),
  //                                   borderSide: BorderSide(
  //                                     color: _hasError
  //                                         ? Colors.redAccent
  //                                         : AppColors.primary
  //                                             .withValues(alpha: 0.5),
  //                                     width: 1.5,
  //                                   ),
  //                                 ),
  //                                 focusedBorder: OutlineInputBorder(
  //                                   borderRadius: BorderRadius.circular(10),
  //                                   borderSide: BorderSide(
  //                                     color: AppColors.primary,
  //                                     width: 2,
  //                                   ),
  //                                 ),
  //                               ),
  //                               onChanged: (value) =>
  //                                   _onPinChanged(index, value),
  //                             ),
  //                           ),
  //                         );
  //                       }),
  //                     ),
  //                   );
  //                 },
  //               ),

  //             // Error message
  //             if (_hasError)
  //               Padding(
  //                 padding: const EdgeInsets.only(top: 12),
  //                 child: Text(
  //                   _errorMessage,
  //                   style: TextStyle(
  //                     fontFamily: Constant.fontFamily,
  //                     fontSize: 13,
  //                     fontVariations: const [FontVariation('wght', 500)],
  //                     color: Colors.redAccent,
  //                     decoration: TextDecoration.none,
  //                   ),
  //                 ),
  //               ),

  //             const SizedBox(height: 8),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }
}

/// Show the themed PIN verification popup
Future<bool?> showThemedPinVerificationPopup(
  BuildContext context, {
  String title = 'Enter Your PIN',
  String subtitle = 'Please enter your 4-digit PIN to continue',
  String? imageUrl,
  int pinLength = 4,
  required Future<bool> Function(String pin) onVerify,
  VoidCallback? onSuccess,
  VoidCallback? onCancel,
}) {
  return GlobalController.withQrProfileHiddenDuring(() async {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ThemedPinVerificationPopup(
        title: title,
        subtitle: subtitle,
        imageUrl: imageUrl,
        pinLength: pinLength,
        onVerify: onVerify,
        onSuccess: onSuccess,
        onCancel: onCancel,
      ),
    );
  });
}
