import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/utils/settings.dart';
import 'package:uuid/uuid.dart';

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  group('AppSettings environment flags', () {
    test('only the matching flag is true', () {
      final dev = AppSettings(AppEnvironment.development);
      final prod = AppSettings(AppEnvironment.production);
      final staging = AppSettings(AppEnvironment.staging);

      expect([dev.isDevelopment, dev.isProduction, dev.isStaging], [true, false, false]);
      expect([prod.isDevelopment, prod.isProduction, prod.isStaging], [false, true, false]);
      expect([staging.isDevelopment, staging.isProduction, staging.isStaging], [false, false, true]);
    });

    test('offline overlay is enabled', () {
      expect(AppSettings(AppEnvironment.production).showOfflineOverlay, isTrue);
    });
  });

  group('AppSettings.countryCodes', () {
    test('development allows additional country codes', () {
      expect(AppSettings(AppEnvironment.development).countryCodes, ['+61', '+94']);
    });

    test('staging and production are limited to Australia', () {
      expect(AppSettings(AppEnvironment.staging).countryCodes, ['+61']);
      expect(AppSettings(AppEnvironment.production).countryCodes, ['+61']);
    });
  });

  group('AppSettings dotenv values', () {
    final settings = AppSettings(AppEnvironment.development);

    test('reads configured values', () {
      dotenv.loadFromString(envString: 'BASE_URL=https://example.invalid\nAPI_KEY=k\nSESSION_KEY=s');

      expect(settings.baseUrl, 'https://example.invalid');
      expect(settings.apiKey, 'k');
      expect(settings.sessionSecretKey, 's');
    });

    test('falls back when keys are missing', () {
      dotenv.loadFromString(envString: 'UNRELATED=1');

      expect(settings.baseUrl, '');
      expect(settings.apiKey, '');
      expect(settings.sessionSecretKey, 'session');
    });
  });

  group('AppSettings device info', () {
    final settings = AppSettings(AppEnvironment.development);

    test('getDevicePlatform maps target platforms', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(settings.getDevicePlatform(), 'ANDROID');
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(settings.getDevicePlatform(), 'IOS');
      debugDefaultTargetPlatformOverride = TargetPlatform.fuchsia;
      expect(settings.getDevicePlatform(), 'UNKNOWN');
    });

    test('getDeviceId is a stable UUID for unsupported platforms', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.fuchsia;
      final first = await settings.getDeviceId();
      final second = await settings.getDeviceId();

      expect(first, second);
      expect(first, const Uuid().v5(Namespace.dns.value, 'UNKNOWN'));
    });

    test('getDeviceId falls back to the unknown UUID when the plugin fails', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;

      expect(await settings.getDeviceId(), const Uuid().v5(Namespace.dns.value, 'UNKNOWN'));
    });
  });

  group('AppSettingValue', () {
    test('stores optional environment overrides', () {
      const value = AppSettingValue<int>(developmentValue: 1, productionValue: 2);

      expect(value.developmentValue, 1);
      expect(value.productionValue, 2);
      expect(value.stagingValue, isNull);
    });
  });
}
