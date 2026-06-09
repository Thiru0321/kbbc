import "package:kbbc/app_imports.dart";
import 'dart:async';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:geolocator/geolocator.dart';
import 'package:kbbc/app/injection.dart' as dependencyinjection;
import 'package:kbbc/push/rxp2app.dart';
import 'package:kbbc/new_ui/theme/theme_service.dart';
import 'app/injection.dart';
import 'firebase_options.dart';
import 'package:firebase_messaging/firebase_messaging.dart' as fcm;

/// Persists FCM data while the app is killed; cold start runs [CustomWidgetExample._processPendingBackgroundPush].
@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(fcm.RemoteMessage message) async {
  await Firebase.initializeApp(
    name: 'wtlc',
    options: DefaultFirebaseOptions.currentPlatform,
  );
  try {
    final prefs = await SharedPreferences.getInstance();
    final data = message.data;
    if (data.containsKey('PatronData')) {
      await prefs.setString(
          'pendingPatronData', data['PatronData']?.toString() ?? '');
    }
    if (data.containsKey('update') ||
        data.containsKey('msupdate') ||
        data.containsKey('msupdatedata')) {
      await prefs.setInt('pendingPushRefresh', 1);
      await prefs.setString('pendingPushData', jsonEncode(data));
    }
  } catch (e) {
    debugPrint('Background message error: $e');
  }
}

void main() {
  runZonedGuarded<Future<void>>(() async {
    // WidgetsFlutterBinding.ensureInitialized();
    // if (Platform.isIOS) {
    //   killStateBeaconCheck();
    // }
    WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
    // Allow content to draw behind status bar (needed for full-bleed headers)
    // Replace edgeToEdge with manual mode to retain nav bar color control
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
    );
    // Use light background with dark icons for status bar by default
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: const Color(0xFF0B3459),
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
    );
    // Initialize secure credential storage before any API calls
    await CredentialProvider.initialize();
    await PinEncryption.initialize();
    // await Upgrader.clearSaved (); // REMOVE this for release builds
    Common.removePreference('isNotFirstCall');

    FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    dependencyinjection.init();
    if (Platform.isAndroid) {
      fcm.FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
    }
    await Firebase.initializeApp(
      name: "wtlc",
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;

    // Initialize dynamic theming
    await ThemeService.initialize();
    await Common.setPreferenceBool('Launch802', false);
    checkAndRequestPermissions();
    String oldVersionNumber = await Common.getPreferenceString('versionNumber');
    if (oldVersionNumber != await RXP2AppSpecific.getAppSpecificVersion()) {
      Common.setPreferenceBool('seen', false);
    }
    await Common.setPreferenceString('updateRecordInitialSetup', 'learning');
    GlobalController.analytics = FirebaseAnalytics.instance;
    // if (Platform.isIOS) {
    //   killStateBeaconCheck();
    // }

    RxpAppConfig.initialize(
        systemID: Constant.systemID,
        rxmemberKeychainKey: Constant.rxmemberKeychainKey,
        rxmemberKeychainService: Constant.rxmemberKeychainService);

    runApp(
      BlocProvider(
        create: (_) => ItemBloc(locator()),
        child: RXP2App(),
      ),
    );
  }, (error, stack) => FirebaseCrashlytics.instance.recordError(error, stack));
}

Future<void> checkAndRequestPermissions() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  prefs.setBool('permissionsRequested', false);
  LocationPermission statusLocation = await Geolocator.checkPermission();

  if ((statusLocation == LocationPermission.denied ||
      statusLocation == LocationPermission.deniedForever)) {
    await Common.removePreference('weatherPermission');
  }
}

Future<void> parseNativePatronApptoRXP2App() async {
  PatronMemmberInfo patronMemmberInfo = PatronMemmberInfo();
  String systemID = Constant.systemID;
  String keychainSIDkey = Constant.rxmemberKeychainKey;

  if (Platform.isIOS) {
    await patronMemmberInfo.parse_TerminalSetupData(systemID, keychainSIDkey);
  }

  await patronMemmberInfo.parse_MemberInfoData_to_UserInfoData(systemID);
}

// Future<void> killStateBeaconCheck() async {
//   try {
//     bool beaconDetected = await Common.getPreferenceBool('RXBeaconDetected');

//     if (beaconDetected) {
//       await Common.setPreferenceBool('RXBeaconDetected', false);

//       bool locationCheck = await flutterBeacon.checkLocationServicesIfEnabled;
//       if (locationCheck) {
//         bool beaconDAF = await RXP2AppSpecific.isAppFeatureEnabled(
//             DeviceAppFeatures.DAF_BEACON);

//         if (beaconDAF) {
//           BuildContext? context;
//           if (context != null) {
//             await initializeBeacon(context, beacon: false);

//             await flutterBeacon.initializeScanning;
//           } else {
//             debugPrint('Context is null, skipping beacon initialization');
//           }
//         }
//       }
//     } else {
//       debugPrint('Beacon not detected');
//       return;
//     }
//   } catch (e, stackTrace) {
//     debugPrint('Error in killStateBeaconCheck: $e');
//     debugPrint(stackTrace.toString());
//   }
// }

Future<void> killStateBeaconCheck() async {
  try {
    bool beaconDetected = await Common.getPreferenceBool('RXBeaconDetected');

    if (beaconDetected) {
      await Common.setPreferenceBool('RXBeaconDetected', false);

      // bool locationCheck = await flutterBeacon.checkLocationServicesIfEnabled;
      // if (locationCheck) {
      //   bool beaconDAF = await RXP2AppSpecific.isAppFeatureEnabled(
      //       DeviceAppFeatures.DAF_BEACON);

      //   if (beaconDAF) {
      //   } else {
      //     debugPrint('DAF_BEACON feature is not enabled');
      //   }
      // } else {
      //   debugPrint('Location services are not enabled');
      // }
    } else {
      debugPrint('Beacon not detected');
    }
  } catch (e, stackTrace) {
    debugPrint('Error in killStateBeaconCheck: $e');
    debugPrint(stackTrace.toString());
  }
}
