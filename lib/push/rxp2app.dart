import 'dart:async';

import 'package:drift/drift.dart' as d;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:kbbc/app_imports.dart';
import 'package:kbbc/command_call.dart';
import 'package:kbbc/popup/popup.dart';
import 'package:kbbc/new_ui/screens/onboarding_screen.dart';
import 'package:push/push.dart';
// import 'package:rxp2_beacon/flutter_beacon.dart';
// import 'package:rxp2_common/presentation/items/bloc/item_bloc.dart';
import 'package:rxp2_common/rxcommon.dart';
// import 'package:rxp2_comms/commonheader.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kbbc/push/platform_specific/android.dart';

import '../app/constant/asset_images.dart';
import '../app/constant/constant.dart';
import '../app/services/refresh_service.dart';
import '../common/rxp2appspecific.dart';
import '../new_ui/theme/app_colors.dart';
import '../custom-widget-tabs.widget.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

bool msUpdateBeacon = false;

/// Set to true once the widget-level push handlers are registered in useEffect.
/// When true, the early main.dart background handler skips showing a
/// notification because the useEffect handler will handle it instead.
bool pushHandlersRegistered = false;
const int pushPopupNotificationId = 0;

/// Global singleton – initialised once in [initializeFlutterLocalNotifications]
/// and reused everywhere (main.dart background handler, foreground display, etc.).
final FlutterLocalNotificationsPlugin rxp2LocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();
bool _rxp2LocalNotificationsInitialized = false;

Future<FlutterLocalNotificationsPlugin>
    initializeFlutterLocalNotifications() async {
  if (_rxp2LocalNotificationsInitialized) return rxp2LocalNotificationsPlugin;
  _rxp2LocalNotificationsInitialized = true;

  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('mipmap/ic_launcher');
  const DarwinInitializationSettings initializationSettingsApple =
      DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false);
  const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsApple,
      macOS: initializationSettingsApple);
  await rxp2LocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: _onLocalNotificationTapped,
  );
  await configureAndroidPushNotificationChannels(rxp2LocalNotificationsPlugin);

  return rxp2LocalNotificationsPlugin;
}

/// Pending payload from a [flutter_local_notifications] tap that arrived
/// before the widget tree was ready (killed-state cold start).
String? _pendingLocalNotificationPayload;

/// Handles taps on notifications created by [flutter_local_notifications].
/// For background taps the app is running so we write to UIMsgStack directly.
/// For killed-state taps we store the payload and let [_handleNotificationLaunch]
/// process it once the widget tree is ready.
void _onLocalNotificationTapped(NotificationResponse response) async {
  final payload = response.payload;
  if (payload == null || payload.isEmpty) return;

  // Clear pending push payload so the resume handler doesn't show a duplicate.
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('pending_push_payload');
  } catch (_) {}

  if (pushHandlersRegistered) {
    // While app is alive (foreground/background), let Push.onNotificationTap
    // be the single source of truth for tap handling to avoid duplicate popups.
    return;
  } else {
    _pendingLocalNotificationPayload = payload;
  }
}

/// Called on app resume (background → foreground) and on cold start (from
/// [startListeningIfNeeded]) to show a popup for notifications that arrived
/// while the app was in background or killed.
Future<void> processPendingPushPayload() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final pending = prefs.getString('pending_push_payload');
    if (pending == null || pending.isEmpty) return;
    await prefs.remove('pending_push_payload');
    final data = jsonDecode(pending) as Map<String, dynamic>;
    await _writeNotificationToUIMsgStack(data);
  } catch (e) {
    debugPrint('Error processing pending push payload: $e');
  }
}

Map<String, dynamic> _normalizePushPayloadMap(Map<String, dynamic> input) {
  final normalized = Map<String, dynamic>.from(input);
  final message = normalized['message'];
  if (message is Map) {
    final messageMap = message.map((k, v) => MapEntry(k.toString(), v));
    final nestedData = messageMap['data'];
    if (nestedData is Map) {
      return nestedData.map((k, v) => MapEntry(k.toString(), v));
    }
    return messageMap;
  }
  return normalized;
}

String _extractAlertFromNormalizedPayload(Map<String, dynamic> data) {
  String alert = data['alert']?.toString() ?? '';
  if (alert.isNotEmpty) return alert;

  if (data.containsKey('aps')) {
    final aps = data['aps'];
    if (aps is String) {
      try {
        final decoded = jsonDecode(aps) as Map<String, dynamic>;
        final apsAlert = decoded['alert'];
        if (apsAlert is Map) {
          final body = apsAlert['body']?.toString() ?? '';
          final title = apsAlert['title']?.toString() ?? '';
          alert = body.isNotEmpty ? body : title;
        } else {
          alert = apsAlert?.toString() ?? '';
        }
      } catch (_) {}
    } else if (aps is Map) {
      final apsMap = aps.map((k, v) => MapEntry(k.toString(), v));
      final apsAlert = apsMap['alert'];
      if (apsAlert is Map) {
        final body = apsAlert['body']?.toString() ?? '';
        final title = apsAlert['title']?.toString() ?? '';
        alert = body.isNotEmpty ? body : title;
      } else {
        alert = apsAlert?.toString() ?? '';
      }
    }
  }
  if (alert.isNotEmpty) return alert;

  final notification = data['notification'];
  if (notification is Map) {
    final notificationMap =
        notification.map((k, v) => MapEntry(k.toString(), v));
    final body = notificationMap['body']?.toString() ?? '';
    final title = notificationMap['title']?.toString() ?? '';
    alert = body.isNotEmpty ? body : title;
  }
  return alert;
}

Future<void> _cachePendingPopupPayloadIfNeeded(
    Map<String, dynamic> data) async {
  final normalized = _normalizePushPayloadMap(data);
  final alert = _extractAlertFromNormalizedPayload(normalized);
  if (alert.isEmpty) return;

  final systemID = normalized['systemid']?.toString() ?? '';
  final displayPopup = systemID.isEmpty ||
      systemID.toLowerCase() == Constant.systemID.toLowerCase();
  if (!displayPopup) return;

  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pending_push_payload', jsonEncode(normalized));
  } catch (_) {}
}

/// Extracts the alert from [data] and writes a NOTIFICATION entry into the
/// UIMsgStack table. The popup is then shown by [startListeningToDataStream]
/// in CustomWidgetExample when the home screen is active.
Future<void> _writeNotificationToUIMsgStack(Map<String, dynamic> data) async {
  final normalized = _normalizePushPayloadMap(data);
  final alert = _extractAlertFromNormalizedPayload(normalized);
  if (alert.isEmpty) return;

  String systemID = normalized['systemid']?.toString() ?? '';
  bool displayPopup = systemID.isEmpty ||
      systemID.toLowerCase() == Constant.systemID.toLowerCase();
  if (!displayPopup) return;

  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setInt('refreshInbox', 1);
  RefreshService().notifyRefresh(-1, source: 'notification');

  var uuid = const Uuid();
  final formattedDate =
      DateFormat('yyyy-MM-ddTHH:mm:ss').format(DateTime.now());
  await Common.uiMsgstackTable.writeUIMsgStackData(
    UIMsgStackCompanion(
      popupSource: d.Value("NOTIFICATION_${uuid.v4()}"),
      performActionMessage: d.Value(alert),
      recordedDateTime: d.Value(formattedDate),
    ),
    'NOTIFICATION',
  );
}

Future deleteFilesInsideDirectory(Directory directory) async {
  if (directory.existsSync()) {
    directory.listSync(recursive: true).forEach((FileSystemEntity entity) {
      if (entity is File) {
        if (kDebugMode) {
          debugPrint("DELETED THE FILE");
        }
        entity.deleteSync();
      }
    });
  }
}

Future<void> deleteSpecificFileInDirectory(
    Directory directory, String fileName) async {
  if (directory.existsSync()) {
    directory.listSync(recursive: true).forEach((FileSystemEntity entity) {
      if (entity is File && entity.uri.pathSegments.last == fileName) {
        if (kDebugMode) {
          debugPrint("DELETING FILE: ${entity.path}");
        }
        entity.deleteSync();
      }
    });
  }
}

// ignore: must_be_immutable
class RXP2App extends HookWidget {
  RXP2App({super.key});

  BuildContext? rxp2Context;

  @override
  Widget build(BuildContext context) {
    rxp2Context = context;
    _initializePushNotifications(context);

    return MaterialApp(
      navigatorKey: navigatorKey,
      theme: ThemeData(
        fontFamily: 'NunitoSans',
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontFamily: 'NunitoSans'),
          displayMedium: TextStyle(fontFamily: 'NunitoSans'),
          displaySmall: TextStyle(fontFamily: 'NunitoSans'),
          headlineLarge: TextStyle(fontFamily: 'NunitoSans'),
          headlineMedium: TextStyle(fontFamily: 'NunitoSans'),
          headlineSmall: TextStyle(fontFamily: 'NunitoSans'),
          titleLarge: TextStyle(fontFamily: 'NunitoSans'),
          titleMedium: TextStyle(fontFamily: 'NunitoSans'),
          titleSmall: TextStyle(fontFamily: 'NunitoSans'),
          bodyLarge: TextStyle(fontFamily: 'NunitoSans'),
          bodyMedium: TextStyle(fontFamily: 'NunitoSans'),
          bodySmall: TextStyle(fontFamily: 'NunitoSans'),
          labelLarge: TextStyle(fontFamily: 'NunitoSans'),
          labelMedium: TextStyle(fontFamily: 'NunitoSans'),
          labelSmall: TextStyle(fontFamily: 'NunitoSans'),
        ),
      ),
      color: Colors.white,
      debugShowCheckedModeBanner: false,
      home: ScreenUtilInit(
        designSize: const Size(320, 568),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return child ?? const SizedBox();
        },
        child: const Splash(),
      ),
    );
  }

  void _initializePushNotifications(BuildContext context) {
    final notificationWhichLaunchedApp = useState<Map<String?, Object?>?>(null);
    final messagesReceived = useState<List<RemoteMessage>>([]);
    final backgroundMessagesReceived = useState<List<RemoteMessage>>([]);
    final tappedNotificationPayloads =
        useState<List<Map<String?, Object?>>>([]);
    final isForegroundNotificationsEnabled = useState(true);

    RXP2AppSpecific.updateSkinType(context);

    useEffect(() {
      StreamSubscription<String>? onNewTokenSubscription;
      StreamSubscription<Map<String?, Object?>>? onNotificationTapSubscription;
      var disposed = false;

      Future<void> setupPush() async {
        // FLN + channels already initialised in main.dart; just guard idempotently.
        await initializeFlutterLocalNotifications();
        if (disposed) return;

        onNewTokenSubscription = Push.instance.onNewToken.listen((token) {
          if (kDebugMode) {
            debugPrint("Just got a new token: $token");
          }
        });

        _handleNotificationLaunch(context, notificationWhichLaunchedApp);
        onNotificationTapSubscription =
            _handleNotificationTap(context, tappedNotificationPayloads);
        _handleForegroundMessages(
            context, messagesReceived, isForegroundNotificationsEnabled);
        _handleBackgroundMessages(context, backgroundMessagesReceived);
        pushHandlersRegistered = true;
      }

      unawaited(setupPush());

      return () {
        disposed = true;
        pushHandlersRegistered = false;
        onNewTokenSubscription?.cancel();
        onNotificationTapSubscription?.cancel();
      };
    }, []);
  }

  void _handleNotificationLaunch(
      BuildContext context,
      ValueNotifier<Map<String?, Object?>?>
          notificationWhichLaunchedApp) async {
    // 1. FCM notification tap from killed state (Push package)
    final message =
        await Push.instance.notificationTapWhichLaunchedAppFromTerminated;
    notificationWhichLaunchedApp.value = message;
    if (message != null) {
      if (kDebugMode) {
        debugPrint(
            'Notification tap launched app from terminated state:\nData: $message');
      }
      // If user tapped, pending manual-open popup is no longer needed.
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('pending_push_payload');
      } catch (_) {}
      if (!context.mounted) return;
      await handleNotificationAlert(message, context);
    }

    // 2. flutter_local_notifications tap from killed state.
    //    _onLocalNotificationTapped stored the payload because the widget
    //    tree wasn't ready yet – process it now.
    if (message == null && _pendingLocalNotificationPayload != null) {
      final payload = _pendingLocalNotificationPayload!;
      _pendingLocalNotificationPayload = null;
      if (context.mounted) {
        try {
          final data = jsonDecode(payload) as Map<String, dynamic>;
          try {
            final prefs = await SharedPreferences.getInstance();
            await prefs.remove('pending_push_payload');
          } catch (_) {}
          await handleNotificationAlert(data, context);
        } catch (e) {
          debugPrint('Error processing local notification launch: $e');
        }
      }
    }
  }

  StreamSubscription<Map<String?, Object?>> _handleNotificationTap(
      BuildContext context,
      ValueNotifier<List<Map<String?, Object?>>> tappedNotificationPayloads) {
    return Push.instance.onNotificationTap.listen((data) async {
      if (kDebugMode) {
        debugPrint('Notification was tapped:\nData: $data');
      }
      tappedNotificationPayloads.value += [data];
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('pending_push_payload');
      } catch (_) {}
      if (context.mounted) {
        await handleNotificationAlert(data, context);
      }
    });
  }

  void _handleForegroundMessages(
      BuildContext context,
      ValueNotifier<List<RemoteMessage>> messagesReceived,
      ValueNotifier<bool> isForegroundNotificationsEnabled) async {
    Push.instance.addOnMessage((message) async {
      if (RXP2AppSpecific.pushMessageID != 0) return;
      RXP2AppSpecific.pushMessageID = 1;
      Future.delayed(const Duration(seconds: 1))
          .then((_) => RXP2AppSpecific.pushMessageID = 0);

      if (kDebugMode) {
        debugPrint(
            'RemoteMessage received while app is in foreground: \nRemoteMessage.Notification: ${message.notification} \ntitle: ${message.notification?.title}\nbody: ${message.notification?.body}\nRemoteMessage.Data: ${message.data}');
      }

      messagesReceived.value += [message];
      unawaited(_processMessageData(
        message,
        context,
        isForegroundNotificationsEnabled.value,
      ).catchError((e, stack) {
        debugPrint('Foreground push processing error: $e\n$stack');
      }));
    });
  }

  void _handleBackgroundMessages(BuildContext context,
      ValueNotifier<List<RemoteMessage>> backgroundMessagesReceived) async {
    Push.instance.addOnBackgroundMessage((message) async {
      try {
        if (kDebugMode) {
          debugPrint(
              'RemoteMessage.Notification: ${message.notification} \ntitle: ${message.notification?.title}\nbody: ${message.notification?.body}\nRemoteMessage.Data: ${message.data}');
        }

        backgroundMessagesReceived.value += [message];
        // Notification display is already handled by the early handler
        // registered in main.dart. Here we only run business-logic
        // processing, wrapped in unawaited to keep the broadcast fast.
        unawaited(_processMessageData(message, context, false).catchError(
          (e, stack) {
            debugPrint('Background push processing error: $e\n$stack');
          },
        ));
      } catch (e, stack) {
        debugPrint('Push background handler error: $e\n$stack');
      }
    });
  }

  Future<void> _processMessageData(RemoteMessage message, BuildContext context,
      bool isForegroundNotificationsEnabled) async {
    final data = _payloadFromRemoteMessage(message);
    if (data.isEmpty) return;

    // For background/killed delivery, persist a popup candidate so manual open
    // can still show one popup on resume (Android + iOS).
    if (!isForegroundNotificationsEnabled) {
      await _cachePendingPopupPayloadIfNeeded(data);
    }

    if (data.containsKey('PatronData')) {
      await handlePatronDataPush(data);
    }

    if (data.containsKey('update')) {
      if (data.containsKey('CompRedirect')) {
        if (context.mounted) {
          await _handleForegroundNotification(data, context);
        }
      } else {
        if (context.mounted) {
          await _handleUpdate(data, context);
        } else if (data['notification'] != null) {
          displayForegroundNotification(data);
        }
      }
      return;
    }

    if (data.containsKey('msupdate') || data.containsKey('msupdatedata')) {
      if (context.mounted) {
        await _handleMSUpdate(data, context, isForegroundNotificationsEnabled);
      }
      return;
    }

    if (isForegroundNotificationsEnabled) {
      if (context.mounted) {
        await _handleForegroundNotification(data, context);
      }
    } else {
      displayForegroundNotification(data);
    }
  }

  Map<String, dynamic> _convertMessageData(Map<dynamic, dynamic> rawData) {
    return rawData.map((key, value) => MapEntry(key.toString(), value));
  }

  Map<String, dynamic> _payloadFromRemoteMessage(RemoteMessage message) {
    final rawData = message.data;
    final Map<String, dynamic> data = rawData == null
        ? <String, dynamic>{}
        : _convertMessageData(rawData as Map<dynamic, dynamic>);
    if (data.isNotEmpty) {
      return data;
    }
    final notification = message.notification;
    if (notification != null) {
      final text = (notification.body?.isNotEmpty ?? false)
          ? notification.body!
          : (notification.title ?? '');
      if (text.isNotEmpty) {
        return {'alert': text};
      }
    }
    return <String, dynamic>{};
  }

  // Future<void> _handleCompRedirect(
  //     Map<String, dynamic> data, BuildContext context) async {
  //   String compRedirectString = data['CompRedirect']?.toString() ?? '';
  //   if (compRedirectString.isNotEmpty) {
  //     await _writeUIMsgStackData(
  //       popupSourcePrefix: "COMP_NOTIFICATION_",
  //       message: data['alert']?.toString() ?? '',
  //       imageUrl: compRedirectString,
  //     );
  //   }
  // }

  Future<void> _handleUpdate(
      Map<String, dynamic> data, BuildContext context) async {
    int itemType = Common.getUpdateCodeType(data['update']?.toString() ?? '');
    await getRefresh(itemType, context);
    if (data['notification'] != null) {
      displayForegroundNotification(data);
    }
  }

  UIMsgStackData? uiMsgStackItem;

  Future<void> _handleMSUpdate(Map<String, dynamic> data, BuildContext context,
      bool isForegroundNotificationsEnabled) async {
    BuildContext? popupContext = PopUpWidgets.beaconPopUpContext;
    if (popupContext != null &&
        popupContext.mounted &&
        isForegroundNotificationsEnabled) {
      // Navigator.of(popupContext, rootNavigator: true).pop();
    }
    msUpdateBeacon = true;
    uiMsgStackItem = await Common.uiMsgstackTable.getTopUIMsgStackData();
    if (uiMsgStackItem != null) {
      await Common.uiMsgstackTable.deleteItem(uiMsgStackItem!.uIMsgStackID);
    }

    CustomWidgetExample.isDialogOpen = false;
    lastUIMsgStackID = 0;
    // bool beaconDAF =
    //     await RXP2AppSpecific.isAppFeatureEnabled(DeviceAppFeatures.DAF_BEACON);
    // bool locationCheck = await flutterBeacon.checkLocationServicesIfEnabled;
    // if (beaconDAF && locationCheck) {
    //   // await initializeBeacon(context, beacon: false);

    //   // await flutterBeacon.initializeScanning;
    // }
  }

  // Future<void> _handleMSUpdateData(
  //     Map<String, dynamic> data, BuildContext context) async {
  //   bool beaconDAF =
  //       await RXP2AppSpecific.isAppFeatureEnabled(DeviceAppFeatures.DAF_BEACON);
  //   if (beaconDAF) {
  //     final BeaconScanner beaconScanner = BeaconScanner.instance;
  //     await beaconScanner.initialize(context, true);
  //     await flutterBeacon.initializeScanning;
  //   }
  // }

  Future<void> _handleForegroundNotification(
      Map<String, dynamic> data, BuildContext context) async {
    if (await RXCommon.isInternetConnected()) {
      await CommandCall.getNotificationInbox();
    }
    if (Platform.isAndroid) {
      await handleNotificationAlertAndroid(data, context);
    } else {
      await handleNotificationAlert(data, context);
    }
  }

  // Future<void> _writeUIMsgStackData({
  //   required String popupSourcePrefix,
  //   required String message,
  //   String? imageUrl,
  // }) async {
  //   var uuid = const Uuid();
  //   final currentDate = DateTime.now();
  //   final formattedCurrentDate =
  //       DateFormat('yyyy-MM-ddTHH:mm:ss').format(currentDate);
  //   String randomUUID = uuid.v4();
  //   await Common.uiMsgstackTable.writeUIMsgStackData(
  //     UIMsgStackCompanion(
  //       popupSource: d.Value("$popupSourcePrefix$randomUUID"),
  //       performActionMessage: d.Value(message),
  //       performActionImageURL:
  //           imageUrl != null ? d.Value(imageUrl) : const d.Value.absent(),
  //       recordedDateTime: d.Value(formattedCurrentDate),
  //     ),
  //     popupSourcePrefix,
  //   );
  // }
  Map<String, dynamic> _getUnwrappedPayload(Map<Object?, Object?> payloadData) {
    if (payloadData.containsKey('message') &&
        payloadData['message'] is Map<Object?, Object?>) {
      var message = payloadData['message'] as Map<Object?, Object?>;
      if (message.containsKey('data') &&
          message['data'] is Map<Object?, Object?>) {
        return (message['data'] as Map<Object?, Object?>)
            .map((key, value) => MapEntry(key.toString(), value));
      }
    }
    return payloadData.map((key, value) => MapEntry(key.toString(), value));
  }

  Future<void> handleNotificationAlert(
      Map<Object?, Object?> payloadData, BuildContext context) async {
    try {
      if (payloadData.isNotEmpty) {
        Map<String, dynamic> unwrappedData = _getUnwrappedPayload(payloadData);

        String alert = _extractAlertFromPayload(unwrappedData);
        SharedPreferences prefs = await SharedPreferences.getInstance();
        if (alert.isNotEmpty) await prefs.setInt('refreshInbox', 1);

        String systemID = "";
        if (unwrappedData.containsKey("systemid")) {
          systemID =
              Common.replaceNullsWithEmpty(unwrappedData["systemid"] as String);
        }

        bool displayPopup = false;

        if (systemID.isEmpty ||
            systemID.toLowerCase() == Constant.systemID.toLowerCase()) {
          displayPopup = true;
        }

        String compRedirectString = '';

        if (displayPopup && alert.isNotEmpty) {
          if (unwrappedData.containsKey('CompRedirect')) {
            compRedirectString = unwrappedData["CompRedirect"].toString();

            if (compRedirectString.isNotEmpty) {
              String alertMsg = await getAlertMessageFromPayload(unwrappedData);
              await handleUIMsgStackData(
                popupSourcePrefix: "COMP_NOTIFICATION_",
                message: alertMsg,
                imageUrl: compRedirectString,
              );
            }
          } else {
            debugPrint('Alert: $alert');
            payloadDatas(alert, systemID);
          }
        } else {
          alert = unwrappedData['alert'] as String? ?? '';
          systemID = unwrappedData['systemid'] as String? ?? '';

          processPayloadData(
            unwrappedData,
            alert,
            systemID,
          );
        }
      } else {
        debugPrint('Payload data is null or empty.');
      }
    } catch (ex) {
      debugPrint('object-----$ex');
    }
  }

  String _extractAlertFromPayload(Map<Object?, Object?> payloadData) {
    if (payloadData.containsKey("aps") &&
        payloadData["aps"] is Map<Object?, Object?>) {
      var aps = payloadData["aps"] as Map<Object?, Object?>;
      if (aps.containsKey("alert")) {
        return aps["alert"].toString();
      }
    }
    if (payloadData['alert'] != null) {
      return payloadData['alert'].toString();
    }

    if (payloadData.containsKey("payload")) {
      final payload = payloadData['payload'];
      if (payload != null) {
        final String jsonString = payload.toString();
        final Map<String, dynamic> data = json.decode(jsonString);
        return data['alert'] ?? '';
      }
    }

    return '';
  }

  Future<String> getAlertMessageFromPayload(
      Map<Object?, Object?> payloadData) async {
    try {
      String alert = '';

      if (payloadData.isNotEmpty) {
        if (Platform.isAndroid) {
          Map<String, dynamic> parsedPayloadData =
              payloadData.map((key, value) => MapEntry(key.toString(), value));

          // Check if 'aps' key exists in the payload
          if (parsedPayloadData.containsKey('aps')) {
            // Object? aps = parsedPayloadData;
            Object? aps = parsedPayloadData['aps'];
            // Decode aps if it's a Map<Object?, Object?> or a JSON string
            Map<String, dynamic> data;
            if (aps is String) {
              data = jsonDecode(aps);
            } else {
              data = (aps as Map<Object?, Object?>)
                  .map((key, value) => MapEntry(key.toString(), value));
            }
            // Assign values from `data`
            alert = data['alert'] ?? '';
          } else {
            // If 'aps' key does not exist, use the payload data directly
            alert = parsedPayloadData['alert'] as String? ?? '';
          }
        } else {
          if (payloadData.containsKey("aps") &&
              payloadData["aps"] is Map<Object?, Object?>) {
            var aps = payloadData["aps"] as Map<Object?, Object?>;

            if (aps.isNotEmpty && aps.containsKey("alert")) {
              alert = aps["alert"].toString();
            }
          }
        }
      } else {
        debugPrint('Payload data is null.');
      }

      return alert;
    } catch (ex) {
      debugPrint('Exception: $ex');
      return '';
    }
  }

  Future<void> handleNotificationAlertAndroid(
      Map<Object?, Object?> payloadData, BuildContext context) async {
    try {
      if (payloadData.isNotEmpty) {
        // Convert payloadData to Map<String, dynamic>
        Map<String, dynamic> unwrappedData = _getUnwrappedPayload(payloadData);

        // Initialize variables
        String alert = _extractAlertFromPayload(unwrappedData);
        String systemID = '';

        if (unwrappedData.containsKey('systemid')) {
          systemID = unwrappedData['systemid'] as String? ?? '';
        }

        bool displayPopup = false;
        if (systemID.isEmpty ||
            systemID.toLowerCase() == Constant.systemID.toLowerCase()) {
          displayPopup = true;
        }

        if (displayPopup && alert.isNotEmpty) {
          if (unwrappedData.containsKey('CompRedirect')) {
            String compRedirectString =
                unwrappedData["CompRedirect"].toString();

            if (compRedirectString.isNotEmpty) {
              String alertMsg = await getAlertMessageFromPayload(unwrappedData);
              await handleUIMsgStackData(
                popupSourcePrefix: "COMP_NOTIFICATION_",
                message: alertMsg,
                imageUrl: compRedirectString,
              );
              return; // Handled as CompRedirect
            }
          }
        }

        // Fallback to standard processing
        // Check if 'aps' key exists in the payload (if delivered via FCM but using APNS format)
        if (unwrappedData.containsKey('aps')) {
          Object? aps = unwrappedData['aps'];
          if (aps != null) {
            // Decode aps if it's a Map<Object?, Object?> or a JSON string
            Map<String, dynamic> data;
            if (aps is String) {
              data = jsonDecode(aps);
            } else {
              data = (aps as Map<Object?, Object?>)
                  .map((key, value) => MapEntry(key.toString(), value));
            }

            // Assign values from `data`
            alert = data['alert'] ?? '';
            systemID = unwrappedData['systemid'] as String? ?? '';

            processPayloadData(
              data,
              alert,
              systemID,
            );
          }
        } else {
          if (!unwrappedData.containsKey('CompRedirect')) {
            // If 'aps' key does not exist, use the payload data directly
            alert = unwrappedData['alert'] as String? ?? '';
            systemID = unwrappedData['systemid'] as String? ?? '';

            processPayloadData(
              unwrappedData,
              alert,
              systemID,
            );
          }
        }
      } else {
        debugPrint('Payload data is null.');
      }
    } catch (ex) {
      debugPrint('Exception: $ex');
    }
  }

  void processPayloadData(
    Map<Object?, Object?> payloadData,
    String alert,
    String systemID,
  ) async {
    if (payloadData.containsKey('alert')) {
      payloadDatas(alert, systemID);
    } else {
      if (payloadData.containsKey('PatronData')) {
        await handlePatronDataPush(payloadData);
      }
    }
  }

  Future<void> payloadDatas(String value, String systemID) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('refreshInbox', 1);
    // Notify so notification inbox server call is invoked and list refreshes from table
    RefreshService().notifyRefresh(-1, source: 'notification');

    bool displayPopup = false;

    if (systemID.isEmpty ||
        systemID.toLowerCase() == Constant.systemID.toLowerCase()) {
      displayPopup = true;
    }

    if (displayPopup) {
      debugPrint('Alert: $value');
      var uuid = const Uuid();
      final currentDate = DateTime.now();
      final formattedCurrentDate =
          DateFormat('yyyy-MM-ddTHH:mm:ss').format(currentDate);
      String randomUUID = uuid.v4();
      await Common.uiMsgstackTable.writeUIMsgStackData(
          UIMsgStackCompanion(
              popupSource: d.Value("NOTIFICATION_$randomUUID"),
              performActionMessage: d.Value(value),
              // performActionImageURL:,
              // itemTitle: d.Value(widget.title),
              recordedDateTime: d.Value(formattedCurrentDate)),
          'NOTIFICATION');

      // PopUpWidgets.iosStylePopup(context, await RXP2AppSpecific.getSystemName(), alert);
    }
  }

  Future<void> handlePatronDataPush(Map<Object?, Object?> payloadData) async {
    if (await Common.userInfoTable.isRegistered() == true) {
      if (payloadData.toString().contains('PatronData')) {
        String? patronData;
        String input = payloadData.toString();

        input = input.substring(1, input.length - 1);

        List<String> keyValuePairs =
            input.split(',').map((pair) => pair.trim()).toList();
        for (String pair in keyValuePairs) {
          List<String> parts = pair.split(':');
          if (parts.length == 2) {
            String key = parts[0].trim();
            String value = parts[1].trim();

            if (key == 'PatronData') {
              patronData = value;
            }
          }
        }

        if (patronData != null && patronData.isNotEmpty) {
          try {
            String convertedData = Common.decodeBase64String(patronData);
            if (convertedData.isNotEmpty) {
              debugPrint("Patron Data is: $convertedData");
              PatronUserInfo patronUserInfo = PatronUserInfo();
              await patronUserInfo.parseMemberInfo_723(convertedData);
            }
          } catch (e) {
            debugPrint("Error decoding base64: $e");
          }
        } else {
          debugPrint("PatronData is null or empty");
        }
      }
    }
  }

  static Future<void> getRefresh(int itemType, BuildContext context) async {
    Future<Map<String, dynamic>> item() async {
      Map<String, dynamic> itemRequestData = {
        'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
        'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
        'appSystemID': Constant.systemID,
        'deviceType': 'RXMEMBER',
        'skinType': await RXP2AppSpecific.getSkinType(),
      };
      return itemRequestData;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();

    if (itemType == ITEM_DAF) {
      CommandCall cmd = CommandCall();
      await prefs.setInt('pushReceivedItem', itemType);
      await cmd.getDeviceAppFeature();
      await Future.delayed(Duration.zero);
      await prefs.remove('refreshItemtype');
    } else {
      await prefs.setInt('pushReceivedItem', itemType);
      if (context.mounted) {
        context.read<ItemBloc>().add(ItemFetched(itemType, await item(),
            status: ItemStatus.initial.toString()));
      }

      await Future.delayed(Duration.zero);
    }
  }

  void displayForegroundNotification(Map<Object?, Object?> payloadData) async {
    var alert = '';
    String jsonString = '';
    if (payloadData.containsKey('aps')) {
      Object? aps = payloadData['aps'];
      if (aps is String) {
        jsonString = aps;
        final data = json.decode(jsonString) as Map<String, dynamic>;
        alert = data['alert']?.toString() ?? '';
      } else if (aps is Map<Object?, Object?>) {
        final data = aps.map((k, v) => MapEntry(k.toString(), v));
        jsonString = jsonEncode(data);
        alert = data['alert']?.toString() ?? '';
      } else {
        jsonString = jsonEncode(payloadData);
      }
    } else {
      alert = payloadData['alert'] as String? ?? '';
      jsonString = jsonEncode(payloadData);
      // jsonString = payloadData.toString();
    }

    {
      String systemID = "";
      if (payloadData.isNotEmpty && payloadData.containsKey("systemid")) {
        systemID =
            Common.replaceNullsWithEmpty(payloadData["systemid"] as String);
      }

      bool displayPopup = false;

      if (systemID.isEmpty ||
          systemID.toLowerCase() == Constant.systemID.toLowerCase()) {
        displayPopup = true;
      }

      if (displayPopup && alert.isNotEmpty) {
        final androidOptions = AndroidNotificationDetails(
            fcmDefaultNotificationChannel.id,
            fcmDefaultNotificationChannel.name,
            channelDescription: fcmDefaultNotificationChannel.description,
            importance: Importance.high,
            priority: Priority.high,
            ticker: "Push notification.",
            icon: '@mipmap/ic_launcher',
            styleInformation: const DefaultStyleInformation(
              false,
              false,
            ));
        const iosOptions = DarwinNotificationDetails(
            presentAlert: true, presentBadge: true, presentSound: true);
        final platformChannelSpecifics =
            NotificationDetails(android: androidOptions, iOS: iosOptions);
        await rxp2LocalNotificationsPlugin.show(
            pushPopupNotificationId,
            await RXP2AppSpecific.getSystemName(),
            alert,
            platformChannelSpecifics,
            payload: jsonString);
      }
    }
  }
}

/// Cold start: apply patron payload stored by [main.dart] `_firebaseBackgroundHandler`.
Future<void> applyPendingPatronDataFromKillState(String patronData) async {
  if (await Common.userInfoTable.isRegistered() != true) return;
  if (patronData.isEmpty) return;
  try {
    final convertedData = Common.decodeBase64String(patronData);
    if (convertedData.isNotEmpty) {
      debugPrint('Patron Data is: $convertedData');
      await PatronUserInfo().parseMemberInfo_723(convertedData);
    }
  } catch (e) {
    debugPrint('Error decoding PatronData after cold start: $e');
  }
}

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  _SplashState createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  bool seen = false;

  @override
  void initState() {
    super.initState();

    checkFirstSeen();
    // initNoInternetListener();
  }

  Future checkFirstSeen() async {
    // Increased delay to show splash screen properly (minimum 1.5 seconds)
    await Future.delayed(const Duration(milliseconds: 1500));
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        seen = (prefs.getBool('seen') ?? false);
      });
    }

    if (!mounted) return;

    if (seen == false) {
      // Navigate to OnboardingScreen if not seen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const OnboardingScreen(),
        ),
      );
    } else {
      // Navigate to CustomWidgetExample if seen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => CustomWidgetExample(
            menuScreenContext: context,
            initIndex: 0,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use theme splash background or solid color
    final splashBgPath = AppColors.splashBgPath;

    return BaseScaffold(
      backgroundColor:
          const Color(0xFF0B3459), // Match native splash (dark blue)
      body: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0B3459), // Dark blue
          image: splashBgPath != null
              ? DecorationImage(
                  image: AssetImage(splashBgPath),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: Center(
          child: Image.asset(
            BrandingAssets.splashScreenLogo,
            width: 120,
            height: 120,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return SvgPicture.asset(
                BrandingAssets.wtlcWhiteLogo,
                width: 120,
                height: 120,
                fit: BoxFit.contain,
              );
            },
          ),
        ),
      ),
    );
  }
}
