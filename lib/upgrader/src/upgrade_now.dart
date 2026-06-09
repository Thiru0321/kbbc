import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kbbc/app/utils/safe_pop.dart';

import '../../app/constant/asset_images.dart';
import '../../app/constant/colors.dart';
import '../../app/constant/constant.dart';
import '../../common/rxp2appspecific.dart';
import 'upgrade_state.dart';
import 'upgrader.dart';

enum UpgradeDialogStyle { cupertino, material }

Future<void> showUpgradeDialog(
    {BuildContext? context,
    required Upgrader upgrader,
    GlobalKey? dialogKey,
    GlobalKey<NavigatorState>? navigatorKey,
    bool barrierDismissible = false,
    UpgradeDialogStyle dialogStyle = UpgradeDialogStyle.material,
    BoolCallback? onIgnore,
    BoolCallback? onLater,
    BoolCallback? onUpdate,
    BoolCallback? shouldPopScope,
    bool isShowIgnore = true,
    bool isShowLater = true,
    bool showReleaseNotes = true,
    TextStyle? cupertinoButtonTextStyle,
    String? updateMessage,
    int? updateFlag}) async {
  bool displayed = false;

  // Ensure context is provided if necessary
  if (context == null && (dialogStyle == UpgradeDialogStyle.material)) {
    throw ArgumentError(
        'context is required for material dialog or when using navigatorKey');
  }

  // Initialize upgrader if not already done
  upgrader.initialize();

  shouldDisplayReleaseNotes() {
    return showReleaseNotes && (upgrader.releaseNotes?.isNotEmpty ?? false);
  }

  void popNavigator(BuildContext context) {
    safePop(context);
    displayed = false;
  }

  void onUserLater(BuildContext context, bool shouldPop) {
    if (upgrader.state.debugLogging) {
      debugPrint('upgrader: button tapped: later');
    }

    // Call onLater callback if provided
    onLater?.call();

    if (shouldPop) {
      popNavigator(context);
    }
  }

  void onUserUpdated(BuildContext context, bool shouldPop) {
    if (upgrader.state.debugLogging) {
      debugPrint('upgrader: button tapped: update now');
    }

    // Call onUpdate callback if provided
    final doProcess = onUpdate?.call() ?? true;

    if (doProcess) {
      upgrader.sendUserToAppStore();
    }

    if (shouldPop) {
      popNavigator(context);
    }
  }

  bool onCanPop() {
    if (upgrader.state.debugLogging) {
      debugPrint('upgrader: onCanPop called');
    }
    if (shouldPopScope != null) {
      final should = shouldPopScope();
      if (upgrader.state.debugLogging) {
        debugPrint('upgrader: shouldPopScope=$should');
      }
      return should;
    }

    return false;
  }

  void showTheDialog({
    Key? key,
    required BuildContext context,
    required String? title,
    required String message,
    required bool barrierDismissible,
  }) {
    if (upgrader.state.debugLogging) {
      debugPrint('upgrader: showTheDialog title: $title');
      debugPrint('upgrader: showTheDialog message: $message');
    }

    // Save the date/time as the last time alerted.
    upgrader.saveLastAlerted();
    showDialog(
      barrierDismissible: barrierDismissible,
      context: context,
      useSafeArea: false,
      builder: (BuildContext context) {
        return PopScope(
          canPop: onCanPop(),
          onPopInvokedWithResult: (didPop, result) {
            if (upgrader.state.debugLogging) {
              debugPrint(
                  'upgrader: showTheDialog onPopInvokedWithResult: $didPop, result: $result');
            }
          },
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 35.0, sigmaY: 35.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Wrap(
                    children: [
                      Center(
                        child: Padding(
                          padding: EdgeInsets.only(top: 10.w),
                          child: Image.asset(
                            AppImages.placholderImagepath,
                            height: 55.w,
                            width: 55.w,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          top: 20.w,
                          left: 30.w,
                          right: 30.w,
                          // bottom: 45.w,
                        ),
                        child: Text(
                          title.toString(),
                          textScaler: const TextScaler.linear(1.0),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: Constant.fontFamily,
                            decoration: TextDecoration.none,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color.fromARGB(255, 255, 255, 255),
                          ),
                          maxLines: 3,
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                      top: 30,
                      left: 30.w,
                      right: 30.w,
                      bottom: 30.w,
                    ),
                    child: Text(
                      message.toString(),
                      textScaler: const TextScaler.linear(1.0),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: Constant.fontFamily,
                        decoration: TextDecoration.none,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color.fromARGB(255, 255, 255, 255),
                      ),
                      maxLines: 3,
                    ),
                  ),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    direction: Axis.vertical,
                    children: [
                      // SizedBox(
                      //   height: 20.w,
                      // ),
                      SizedBox(
                        width: 200.w,
                        height: 40.w,
                        child: ElevatedButton(
                            style: ButtonStyle(
                                backgroundColor: WidgetStatePropertyAll(
                                    ThemeColors.primaryColor),
                                overlayColor: const WidgetStatePropertyAll(
                                    Color.fromARGB(29, 255, 255, 255))),
                            onPressed: () =>
                                onUserUpdated(context, upgrader.blocked()),
                            child: Text(
                              'Update Now',
                              textScaler: const TextScaler.linear(1.0),
                              style: TextStyle(
                                  fontFamily: Constant.fontFamily,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.sp,
                                  color: ThemeColors.white),
                            )),
                      ),
                      SizedBox(
                        height: 10.h,
                      ),
                      Visibility(
                        visible: updateFlag == 2,
                        child: SizedBox(
                          width: 200.w,
                          height: 40.w,
                          child: TextButton(
                              style: const ButtonStyle(
                                  overlayColor: WidgetStatePropertyAll(
                                      Color.fromARGB(19, 2, 158, 220))),
                              onPressed: () => onUserLater(context, true),
                              child: Text(
                                'Update Later',
                                textScaler: const TextScaler.linear(1.0),
                                style: TextStyle(
                                    decoration: TextDecoration.underline,
                                    decorationColor: ThemeColors.white,
                                    fontFamily: Constant.fontFamily,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.sp,
                                    color: ThemeColors.white),
                              )),
                        ),
                      )
                    ],
                  )
                ],
              ),
            ),
          ),

          // alertDialog(
          //   key,
          //   title ?? '',
          //   message,
          //   releaseNotes,
          //   context,
          //   widget.dialogStyle == UpgradeDialogStyle.cupertino,
          //   messages,
          // ),
        );
      },
    );
  }

  Future<void> checkVersion({required BuildContext context}) async {
    final shouldDisplay = upgrader.shouldDisplayUpgrade();
    if (upgrader.state.debugLogging) {
      debugPrint(
          'upgrader: shouldDisplayReleaseNotes: $shouldDisplayReleaseNotes');
    }
    if (shouldDisplay) {
      displayed = true;
      Future.delayed(const Duration(milliseconds: 0), () async {
        if (!context.mounted) return;
        showTheDialog(
          key: dialogKey ?? const Key('upgrader_alert_dialog'),
          context: context,
          title:
              '${await RXP2AppSpecific.getSystemName()}\nrequires an update to continue',
          message: updateMessage.toString(),
          barrierDismissible: barrierDismissible,
        );
      });
    }
  }

  upgrader.stateStream.listen((UpgraderState state) {
    if (state.versionInfo != null) {
      if (upgrader.state.debugLogging) {
        debugPrint("upgrader: need to evaluate version");
      }
      if (!context!.mounted) return;
      if (!displayed) {
        final checkContext =
            navigatorKey != null && navigatorKey.currentContext != null
                ? navigatorKey.currentContext!
                : context;
        checkVersion(context: checkContext);
      }
    }
  });
}
