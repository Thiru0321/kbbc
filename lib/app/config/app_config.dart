// ignore_for_file: constant_identifier_names

/// Application configuration loaded from environment variables.
/// Use --dart-define to pass values at build time:
/// flutter run --dart-define=SYSTEM_ID=venuemetro --dart-define=ENVIRONMENT=dev
class AppConfig {
  // Environment detection
  static const String environment = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'dev',
  );

  static bool get isProduction => environment == 'prod';
  static bool get isDevelopment => environment == 'dev';
  static bool get isStaging => environment == 'staging';

  // System configuration - can be overridden via dart-define
  static const String systemID = String.fromEnvironment(
    'SYSTEM_ID',
    defaultValue: 'wtlc',
    // defaultValue: 'venuemetro',
  );

  // Storage URLs - derived from systemID
  static String get storageBaseUrl =>
      'https://trace05ds.blob.core.windows.net/$systemID';

  static String get devStorageBaseUrl =>
      'https://trace05ds.blob.core.windows.net/$systemID';

  // Use dev storage in non-production
  static String get storage =>
      isProduction ? storageBaseUrl : devStorageBaseUrl;

  // Keychain configuration
  static const String keychainSystemID = systemID;
  static const String rxmemberKeychainService = 'flutter_keychain';
  static String get rxmemberKeychainKey => 'RXMEMBERSystemID_$systemID';

  // Payment configuration - should be overridden in production
  static const String applePayMerchantID = String.fromEnvironment(
    'APPLE_PAY_MERCHANT_ID',
    defaultValue: 'merchant.sandbox.redeemx.net',
  );

  static const String paymentGateway = String.fromEnvironment(
    'PAYMENT_GATEWAY',
    defaultValue: 'windcave',
  );

  static const String gpGatewayMerchantID = String.fromEnvironment(
    'GP_GATEWAY_MERCHANT_ID',
    defaultValue: 'c6ae620aa3b29c1cd966ef1c08b1ce0c2483567b',
  );

  // System display name
  static const String systemName = String.fromEnvironment(
    'SYSTEM_NAME',
    defaultValue: 'Wests Entertainment Group',
  );

  // Font configuration
  static const String fontFamily = 'NunitoSans';
}

/// Firebase configuration loaded from environment.
/// For production, pass these via --dart-define at build time.
class FirebaseConfig {
  // Android configuration
  static const String androidApiKey = String.fromEnvironment(
    'FIREBASE_ANDROID_API_KEY',
    defaultValue: 'AIzaSyDhIsBVADFBNGXFR1rwQg6OnR1k4xdEidA',
  );

  static const String androidAppId = String.fromEnvironment(
    'FIREBASE_ANDROID_APP_ID',
    defaultValue: '1:495825520315:android:ca1a228f1b5565ca570b9e',
  );

  // iOS configuration
  static const String iosApiKey = String.fromEnvironment(
    'FIREBASE_IOS_API_KEY',
    defaultValue: 'AIzaSyCvJ_JS-2kzV7HNruVBR1lOMOxBd1io4wc',
  );

  static const String iosAppId = String.fromEnvironment(
    'FIREBASE_IOS_APP_ID',
    defaultValue: '1:609031357634:ios:e776330a4565b1af19675b',
  );

  // Shared configuration
  static const String messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
    defaultValue: '609031357634',
  );

  static const String projectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'wtlc-6f8af',
  );

  static const String storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
    defaultValue: 'wtlc-6f8af.firebasestorage.app',
  );

  static const String androidClientId = String.fromEnvironment(
    'FIREBASE_ANDROID_CLIENT_ID',
    defaultValue:
        '609031357634-00i685g26icj6efa73lkso17j04cjm2h.apps.googleusercontent.com',
  );

  static const String iosClientId = String.fromEnvironment(
    'FIREBASE_IOS_CLIENT_ID',
    defaultValue:
        '609031357634-snqdt5sur51eikd1k5c928vtj42lqsu4.apps.googleusercontent.com',
  );

  static const String iosBundleId = String.fromEnvironment(
    'FIREBASE_IOS_BUNDLE_ID',
    defaultValue: 'net.redeemx.patron.kbbc',
  );
}
