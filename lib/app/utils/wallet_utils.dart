import 'package:wtlc/app_imports.dart';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import 'package:wtlc/app/constant/deviceappfeatures.dart';

/// Utility class for handling wallet operations (Apple Wallet & Google Wallet)
class WalletUtils {
  /// Handles adding pass to Apple Wallet (iOS) or Google Wallet (Android)
  ///
  /// This method:
  /// - Checks internet connection
  /// - Shows loading dialog
  /// - Fetches pass data from server
  /// - Adds pass to appropriate wallet based on platform
  /// - Handles errors gracefully
  static Future<void> addPassToWallet(BuildContext context) async {
    // Check internet connection
    if (await RXCommon.isInternetConnected() == false) {
      if (!context.mounted) return;
      String errorMessage = await Common.messageTable.getMessagesByCode('100');
      PopUpWidgets.iosStylePopup(
          context, await RXP2AppSpecific.getSystemName(), errorMessage);
      return;
    }

    // Show loading dialog
    if (!context.mounted) return;
    PopUpWidgets.showonlyLoadingDialog(context);

    try {
      // Get account ID and pass URL
      String accountID = await Common.userInfoTable.getUserAccountID();
      String passURL = await RXCommon.getDeviceAppFeature
          .getDeviceAppFutureMessage(DeviceAppFeatures.DAF_RXPASSWALLET);

      Map<String, dynamic> inputData = {
        'passURL': Common.replaceNullsWithEmpty(passURL),
        'accountID': accountID,
        'systemID': Constant.systemID,
        'venueSID': Constant.systemID,
      };

      // Handle platform-specific wallet integration
      if (Platform.isIOS) {
        // Apple Wallet for iOS
        RXPass pass = RXPass();
        var passData = await pass.addPassestoAppleWallet(inputData);

        if (!context.mounted) return;
        Navigator.of(context, rootNavigator: true)
            .pop(); // Close loading dialog

        if (passData.isNotEmpty) {
          if (await RXCommon.isInternetConnected() != false) {
            await RXP2AppSpecific.applePasskitPlugin.addPass(passData);
          }
        }
      } else if (Platform.isAndroid) {
        // Google Wallet for Android
        RXPass pass = RXPass();
        String googlePassURL = await pass.addPassestoGoogleWallet(inputData);

        if (!context.mounted) return;
        Navigator.of(context, rootNavigator: true)
            .pop(); // Close loading dialog

        if (googlePassURL.isNotEmpty) {
          if (await RXCommon.isInternetConnected() != false) {
            await launchUrl(Uri.parse(googlePassURL));
          }
        }
      } else {
        // Unsupported platform
        if (!context.mounted) return;
        Navigator.of(context, rootNavigator: true)
            .pop(); // Close loading dialog
        debugPrint('Wallet not supported on this platform');
      }
    } catch (e) {
      // Close loading dialog on error
      if (context.mounted) {
        safePop(context, rootNavigator: true);
      }
      debugPrint('Error adding pass to wallet: $e');
    }
  }
}
