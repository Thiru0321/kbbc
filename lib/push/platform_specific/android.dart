import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

const debugChannel = AndroidNotificationChannel(
  'debug',
  'Debug',
  description:
      'This channel is used to demo all notifications manually for development/debug purposes.',
  importance: Importance.max,
);

const toiletPaperChannel = AndroidNotificationChannel(
  'toilet_paper',
  'Toilet Paper',
  description:
      'This channel is used to notify you when toilet paper has run out.',
  importance: Importance.max,
);

/// Must match com.google.firebase.messaging.default_notification_channel_id
/// in AndroidManifest.xml so FCM can show notifications when app is killed.
const fcmDefaultNotificationChannel = AndroidNotificationChannel(
  'high_importance_channel',
  'High importance notifications',
  description: 'Default channel for Firebase Cloud Messaging.',
  importance: Importance.high,
);

Future<void> configureAndroidPushNotificationChannels(
  FlutterLocalNotificationsPlugin plugin,
) async {
  if (!Platform.isAndroid) {
    return;
  }

  final androidNotifications =
      plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
  if (androidNotifications == null) {
    return;
  }

  await androidNotifications.createNotificationChannel(debugChannel);
  await androidNotifications.createNotificationChannel(toiletPaperChannel);
  await androidNotifications
      .createNotificationChannel(fcmDefaultNotificationChannel);
}

 