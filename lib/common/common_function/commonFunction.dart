import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wtlc/common/rxp2appspecific.dart';

import '../../popup/popup.dart';

/// Closes the IME before a dialog or route so Android does not lay out the
/// overlay while the keyboard inset is still animating (avoids jump/white gap).
Future<void> dismissKeyboardForModalOverlay(BuildContext context) async {
  if (!context.mounted) return;
  FocusManager.instance.primaryFocus?.unfocus();
  await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
  if (Platform.isAndroid) {
    await Future<void>.delayed(const Duration(milliseconds: 120));
  }
}

Future<void> showNoInternetPopup(
    BuildContext context, String errorMessage) async {
  await dismissKeyboardForModalOverlay(context);
  if (!context.mounted) return;

  final systemName = await RXP2AppSpecific.getSystemName();

  if (!context.mounted) return;

  PopUpWidgets.iosStylePopup(context, systemName, errorMessage);
}
