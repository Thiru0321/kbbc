import 'package:timeago/timeago.dart' as timeago;

import '../../../app_imports.dart';

String convertDateFormat(String originalDate) {
  final parsedDate = DateTime.parse(originalDate);
  final now = DateTime.now();

  final difference = now.difference(parsedDate);

  final convertedDate = timeago.format(now.subtract(difference));

  return convertedDate;
}

class AuthService {
  static Future<void> checkAuth() async {
    bool registered = await Common.userInfoTable.isRegistered();
    String login = await Common.userInfoTable.getLoggedInStatus();

    GlobalController.isRegistered = registered;
    GlobalController.isLogIn = login;
  }
}
