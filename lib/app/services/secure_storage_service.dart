import 'package:flutter/foundation.dart';
import 'package:rxp2_keychain/flutter_keychain.dart';

/// Centralized secure storage service using iOS Keychain / Android Keystore.
/// Use this for all sensitive data storage instead of SharedPreferences.
class SecureStorageService {
  static final SecureStorageService _instance =
      SecureStorageService._internal();
  factory SecureStorageService() => _instance;
  SecureStorageService._internal();

  /// Keychain service identifier
  static const String _keychainService = 'net.redeemx.patron.kbbc';

  // Storage keys for sensitive data
  static const String keyUserPin = 'user_pin';
  static const String keyUserToken = 'user_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyDeviceId = 'device_id';
  static const String keyAccountId = 'account_id';
  static const String keySessionId = 'session_id';
  static const String keyEncryptionKey = 'encryption_key';
  static const String keyBiometricEnabled = 'biometric_enabled';

  /// Store a value securely in the keychain
  Future<bool> setSecure(String key, String value) async {
    try {
      await FlutterKeychain.put(
        key: key,
        value: value,
        keychain_service: _keychainService,
      );
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SecureStorage: Error storing $key: $e');
      }
      return false;
    }
  }

  /// Retrieve a value from the keychain
  Future<String?> getSecure(String key) async {
    try {
      return await FlutterKeychain.get(
        key: key,
        keychainService: _keychainService,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SecureStorage: Error retrieving $key: $e');
      }
      return null;
    }
  }

  /// Remove a value from the keychain
  Future<bool> removeSecure(String key) async {
    try {
      await FlutterKeychain.remove(
        key: key,
        keychainService: _keychainService,
      );
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SecureStorage: Error removing $key: $e');
      }
      return false;
    }
  }

  /// Clear all secure storage
  Future<bool> clearAll() async {
    try {
      // Clear known keys
      final keys = [
        keyUserPin,
        keyUserToken,
        keyRefreshToken,
        keyDeviceId,
        keyAccountId,
        keySessionId,
        keyEncryptionKey,
        keyBiometricEnabled,
      ];

      for (final key in keys) {
        await removeSecure(key);
      }
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SecureStorage: Error clearing all: $e');
      }
      return false;
    }
  }

  // Convenience methods for common operations

  /// Store user PIN securely
  Future<bool> setUserPin(String pin) => setSecure(keyUserPin, pin);

  /// Get user PIN
  Future<String?> getUserPin() => getSecure(keyUserPin);

  /// Remove user PIN
  Future<bool> removeUserPin() => removeSecure(keyUserPin);

  /// Store authentication token
  Future<bool> setAuthToken(String token) => setSecure(keyUserToken, token);

  /// Get authentication token
  Future<String?> getAuthToken() => getSecure(keyUserToken);

  /// Store device ID
  Future<bool> setDeviceId(String deviceId) => setSecure(keyDeviceId, deviceId);

  /// Get device ID
  Future<String?> getDeviceId() => getSecure(keyDeviceId);

  /// Store account ID
  Future<bool> setAccountId(String accountId) =>
      setSecure(keyAccountId, accountId);

  /// Get account ID
  Future<String?> getAccountId() => getSecure(keyAccountId);

  /// Check if a key exists in secure storage
  Future<bool> hasKey(String key) async {
    final value = await getSecure(key);
    return value != null && value.isNotEmpty;
  }
}
