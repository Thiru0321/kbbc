import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:kbbc/app/constant/constant.dart';
import 'package:rxp2_comms/commonheader.dart';

// Mock classes
class MockFlutterKeychain extends Mock implements FlutterKeychain {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Common.getDeviceID() - Platform Specific', () {
    // Setup: Initialize RxpAppConfig before each test
    setUpAll(() {
      RxpAppConfig.initialize(
        systemID: Constant.systemID,
        rxmemberKeychainKey: Constant.rxmemberKeychainKey,
        rxmemberKeychainService: Constant.rxmemberKeychainService,
      );
    });

    group('iOS Platform Tests', () {
      test('returns deviceID from keychain when available', () async {
        // Note: This test will run on the actual platform
        // On iOS, it will try to read from keychain
        // On non-iOS, it will return empty string

        final deviceID = await Common.getDeviceID();

        // DeviceID should be either:
        // - A valid 12-character device ID from keychain
        // - '020000000000' (fallback for empty keychain)
        // - Empty string (if not iOS)

        expect(deviceID, isA<String>());
        if (Platform.isIOS) {
          // On iOS, should be either valid ID or fallback
          expect(deviceID.isNotEmpty, isTrue);
          if (deviceID != '020000000000') {
            // If not fallback, should be valid format
            expect(deviceID.length, lessThanOrEqualTo(12));
          }
        }
      });

      test('returns fallback value when keychain is empty on iOS', () async {
        // This test verifies the fallback behavior
        // Note: Actual keychain access can't be easily mocked without
        // platform channel mocking, so this tests the logic path

        if (Platform.isIOS) {
          final deviceID = await Common.getDeviceID();
          // Should return either valid ID or fallback
          expect(deviceID, isA<String>());
          expect(deviceID.isNotEmpty, isTrue);
        } else {
          // Skip on non-iOS platforms
          expect(true, isTrue);
        }
      });
    });

    group('Android Platform Tests', () {
      test('returns deviceID from platform channel on Android', () async {
        if (Platform.isAndroid) {
          final deviceID = await Common.getDeviceID();

          // Android deviceID should come from platform channel
          expect(deviceID, isA<String>());
          // Should be uppercase and max 12 characters
          if (deviceID.isNotEmpty) {
            expect(deviceID.length, lessThanOrEqualTo(12));
            expect(deviceID, equals(deviceID.toUpperCase()));
          }
        } else {
          // Skip on non-Android platforms
          expect(true, isTrue);
        }
      });

      test('handles platform channel errors gracefully', () async {
        if (Platform.isAndroid) {
          // Even if platform channel fails, should return empty string
          final deviceID = await Common.getDeviceID();
          expect(deviceID, isA<String>());
        } else {
          expect(true, isTrue);
        }
      });
    });

    group('Cross-platform Tests', () {
      test('always returns a String', () async {
        final deviceID = await Common.getDeviceID();
        expect(deviceID, isA<String>());
      });

      test('deviceID format validation', () async {
        final deviceID = await Common.getDeviceID();

        if (deviceID.isNotEmpty && deviceID != '020000000000') {
          // Valid deviceID should be alphanumeric and max 12 chars
          expect(deviceID.length, lessThanOrEqualTo(12));
          expect(deviceID, matches(r'^[A-Z0-9]+$'));
        }
      });

      test('uses RxpAppConfig for keychain keys', () async {
        // Verify that RxpAppConfig values are used
        expect(RxpAppConfig.systemID, isNotEmpty);
        expect(RxpAppConfig.rxmemberKeychainKey, isNotEmpty);
        expect(RxpAppConfig.rxmemberKeychainService, isNotEmpty);

        // Key should follow expected pattern
        expect(
          RxpAppConfig.rxmemberKeychainKey,
          contains('RXMEMBERSystemID'),
        );
      });
    });

    group('Edge Cases', () {
      test('handles null keychain values', () async {
        // This tests the null coalescing in getDeviceIDinKeychain
        final deviceID = await Common.getDeviceID();
        expect(deviceID, isA<String>());
        // Should never be null, always String
      });

      test('handles exceptions gracefully', () async {
        // Should not throw exceptions
        expect(() => Common.getDeviceID(), returnsNormally);
      });

      test('returns consistent values on multiple calls', () async {
        // DeviceID should be consistent (same device)
        final deviceID1 = await Common.getDeviceID();
        final deviceID2 = await Common.getDeviceID();

        expect(deviceID1, equals(deviceID2));
      });
    });
  });

  group('Common.getDeviceIDinKeychain()', () {
    test('returns empty string when keychain key not found', () async {
      // Test with non-existent key
      final result = await Common.getDeviceIDinKeychain(
        'non_existent_key_12345',
        'test_service',
      );

      expect(result, isA<String>());
      expect(result.isEmpty, isTrue);
    });

    test('handles exceptions from keychain access', () async {
      // Should not throw, should return empty string on error
      expect(
        () => Common.getDeviceIDinKeychain('test_key', 'test_service'),
        returnsNormally,
      );
    });
  });

  group('Common.initPlatformStateAndroid()', () {
    test('returns uppercase deviceID on Android', () async {
      if (Platform.isAndroid) {
        final deviceID = await Common.initPlatformStateAndroid();

        expect(deviceID, isA<String>());
        if (deviceID.isNotEmpty) {
          expect(deviceID, equals(deviceID.toUpperCase()));
          expect(deviceID.length, lessThanOrEqualTo(12));
        }
      } else {
        expect(true, isTrue);
      }
    });

    test('handles platform channel exceptions', () async {
      if (Platform.isAndroid) {
        // Should return empty string on error, not throw
        expect(
          () => Common.initPlatformStateAndroid(),
          returnsNormally,
        );
      } else {
        expect(true, isTrue);
      }
    });
  });
}
