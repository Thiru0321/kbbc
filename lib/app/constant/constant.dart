// ignore_for_file: constant_identifier_names

import '../config/app_config.dart';

/// Application constants.
/// Sensitive configuration values are now loaded from AppConfig (environment variables).
/// Use --dart-define to override at build time.
class Constant {
  // System ID - loaded from environment, defaults to 'venuemetro'

  static String get systemID => AppConfig.systemID;

  /// Keychain Code
  static String get rxmemberKeychainSystemID => AppConfig.keychainSystemID;
  static String get rxmemberKeychainService =>
      AppConfig.rxmemberKeychainService;
  static String get rxmemberKeychainKey => AppConfig.rxmemberKeychainKey;

  // Font configuration - must remain const for use in const widget constructors
  static const String fontFamily = 'NunitoSans';

  // Storage URLs - environment-aware (dev vs prod)
  static String get storage => AppConfig.storage;
  static String get storageRootPath => AppConfig.storage;

  // System display name - can be updated at runtime via cachedSystemName
  static String? _cachedSystemName;
  static set cachedSystemName(String? value) => _cachedSystemName = value;
  static String get systemName => _cachedSystemName ?? AppConfig.systemName;

  // Payment configuration - loaded from environment
  static String get applePayMerchantID => AppConfig.applePayMerchantID;
  static String get paymentGateway => AppConfig.paymentGateway;
  static String get gPGatewayMerchantID => AppConfig.gpGatewayMerchantID;
  static const double footernormal = 30.0;
  static const double footerSelected = 75.0;

  static const double homeWidgetImage = 130.0;
  static const double quickviewwidget = 220.0;
  static const double drawericonSize = 35.0;
  static const double imageheader = 200.0;
  static const double cardHeight100 = 100.0;
  static const double giftwidth = 180.0;
  static const double cardHeight190 = 190.0;
  static const double cardHeight119 = 119.0;
  static const double cardWidth120 = 120.0;
  static const double cardWidth10 = 20.0;
  static const double cardHeight19 = 19.0;
  static const double cardHeight20 = 20.0;
  static const double cardHeight48 = 48.0;
  static const double cardHeight22 = 22.0;
  static const double cardHeight98 = 98.0;
  static const double cardHeight104 = 104.0;
  static const double cardHeight14 = 14;
  static const double cornerRadius18 = 18;
  static const double cornerRadius10 = 10;
  static const double cornerRadius12 = 12;
  static const double cornerRadius08 = 8;
  static const double cornerRadius20 = 20;
  static const double cornerRadius40 = 40;
  static const double borderWidth02 = 2;
  static const double borderWidth03 = 3;
  static const double borderWidth04 = 4;
  static const double borderWidth13 = 13;
  static const double borderWidth16 = 16;
  static const double padding05 = 5;
  static const double padding10 = 10;
  static const double padding15 = 15;
  static const double padding20 = 20;
  static const double padding25 = 25;
  static const double padding50 = 50;
  static const double imageHeight = 85.0;
  static const double imageHeight35 = 35.0;

  static const double thickness04 = 0.4;

  static const int maxLines02 = 2;
  static const double homepageMyRewardsCardHeight = 230;
  static const double homepageGiftShopCardHeight = 230;
  static const double homepageCardImageHeight = 200.0;
  static const double homepageCardImageWidth = 200.0;
  static const double imageHeightWhatsOn = 330.0;
  static const double imageHeightMore = 330.0;
}

//RBase Key
String appLinkKey = "";
String appLinkDomainURL = "";
String deferredDataOutput = "";
