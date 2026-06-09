import 'package:flutter/foundation.dart';

class Applog {
  static printlog(String msg) {
    if (kDebugMode) {
      debugPrint('vnusample $msg');
    }
  }
}
