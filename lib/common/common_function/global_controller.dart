import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:wtlc/app/state/app_state.dart';
import 'package:rxp2_common/rxcommon.dart';

/// @deprecated Use [AppState] instead for new code.
/// This class is maintained for backward compatibility.
/// All state is now delegated to [AppState.instance].
class GlobalController {
  static bool dyncamicLinkStreamListener = false;
  static bool dyncamicLinkStreamListener1 = false;
  static bool isGameLaunch = false;
  static bool isBubblePage = false;
  static String isLogIn = '';
  static bool isRegistered = false;
  static bool get isClickDisabled => AppState.instance.isClickDisabled;
  static set isClickDisabled(bool value) =>
      AppState.instance.isClickDisabled = value;

  static bool get singleClick => AppState.instance.singleClick;
  static set singleClick(bool value) => AppState.instance.singleClick = value;

  static bool get showPopup => AppState.instance.showPopup;
  static set showPopup(bool value) => AppState.instance.showPopup = value;

  static FirebaseAnalytics get analytics => AppState.instance.analytics;
  static set analytics(FirebaseAnalytics value) =>
      AppState.instance.initAnalytics(value);

  static Stream<List<UIMsgStackData>> get dataStream =>
      AppState.instance.dataStream;

  static bool get uiMsgStackStreamListener =>
      AppState.instance.uiMsgStackStreamListener;
  static set uiMsgStackStreamListener(bool value) =>
      AppState.instance.uiMsgStackStreamListener = value;

  static bool get dynamicLinkStreamListener =>
      AppState.instance.dynamicLinkStreamListener;
  static set dynamicLinkStreamListener(bool value) =>
      AppState.instance.dynamicLinkStreamListener = value;

  static bool get dynamicLinkStreamListener1 =>
      AppState.instance.dynamicLinkStreamListener1;
  static set dynamicLinkStreamListener1(bool value) =>
      AppState.instance.dynamicLinkStreamListener1 = value;

  /// WTLC does not implement FRSL-style profile QR hiding. Kept so popups and
  /// [card.dart] compile; [isQRVisible] stays at [false] (QR row visible).
  static final ValueNotifier<bool> isQRVisible =
      ValueNotifier<bool>(false);

  /// Bottom tab index for listeners (e.g. profile card). Not used to blank QR
  /// on iOS in WTLC the way FRSL does.
  static final ValueNotifier<int> activeTabIndex =
      ValueNotifier<int>(0);

  /// Runs [body] only. FRSL would hide profile QR during sensitive flows; WTLC
  /// does not.
  static Future<T> withQrProfileHiddenDuring<T>(
    Future<T> Function() body,
  ) =>
      body();
}
