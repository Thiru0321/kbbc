import 'package:flutter/material.dart';
import 'package:kbbc/app/presentation/common/pages/webview.dart';
import 'package:kbbc/app/presentation/registration/common_registration.dart';
import 'package:kbbc/common/rxp2appspecific.dart';
import 'package:rxp2_common/rxcommon.dart';
import '../../../../persistentBottomNavigationBar/persistent_tab_view.dart';
import '../../common/pages/item_click.dart' show showEmailOrderPopup;

/// Data model for booking button configuration
class BookingConfig {
  final String title;
  final String imageUrl;
  final String url;
  final String placeholderImage;

  const BookingConfig({
    required this.title,
    required this.imageUrl,
    required this.url,
    required this.placeholderImage,
  });

  factory BookingConfig.fromJson(String jsonString) {
    final map = jsonDecode(jsonString) as Map<String, dynamic>;
    return BookingConfig(
      title: map['T'] ?? '',
      imageUrl: map['IMG'] ?? '',
      url: map['URL'] ?? '',
      placeholderImage: map['PIMG'] ?? '',
    );
  }
}

/// Reusable booking button widget
class BookingButton extends StatelessWidget {
  final BookingConfig config;
  final bool requiresEmailCheck;
  final Function(String email)? onEmailUpdate;
  final VoidCallback? onClose;

  const BookingButton({
    super.key,
    required this.config,
    this.requiresEmailCheck = false,
    this.onEmailUpdate,
    this.onClose,
  });

  Future<void> _handleTap(BuildContext context) async {
    if (await Common.userInfoTable.isRegistered() == false) {
      if (!context.mounted) return;
      redirectToRegisterPage(context);
      return;
    }

    final updateInfoString = await RXP2AppSpecific.frameUpdateInfoJSCode(
      '',
      '',
      '',
      '',
      '',
      '',
      '',
    );

    if (requiresEmailCheck) {
      final res = await Common.userInfoTable.getUserInfoData();
      final email = res.isNotEmpty ? (res.first.email ?? '') : '';

      if (email.isEmpty) {
        if (!context.mounted) return;
        showEmailOrderPopup(
          context,
          config.url,
          config.title,
          updateInfoString,
          onUpdate: onEmailUpdate != null ? (e) => onEmailUpdate!(e) : (_) {},
          onClose: onClose ?? () {},
        );
        return;
      }
    }

    if (!context.mounted) return;
    PersistentNavBarNavigator.pushNewScreen(
      context,
      screen: WebView(
        clickevent: config.url,
        input: updateInfoString,
        title: config.title,
        itemType: '',
        transId: '',
      ),
      withNavBar: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _handleTap(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          config.title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// Helper to parse booking configs from device config
class BookingConfigParser {
  static List<BookingConfig> parseFromSubsystem(
    Map<String, dynamic> subsystem,
  ) {
    final configs = <BookingConfig>[];

    final bookingTypes = [
      'FnBOrdering',
      'EventBooking',
      'ResortBooking',
      'TableBooking',
      'TransportBooking',
    ];

    for (final type in bookingTypes) {
      final jsonString = subsystem[type];
      if (jsonString != null && jsonString.toString().isNotEmpty) {
        try {
          configs.add(BookingConfig.fromJson(jsonString));
        } catch (_) {
          // Skip invalid configs
        }
      }
    }

    return configs;
  }
}
