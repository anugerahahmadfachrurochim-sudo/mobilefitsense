import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('defaults to the Android emulator host', () {
      expect(AppConfig.apiBaseUrl, 'http://10.0.2.2:8081');
    });

    test('exposes a positive request timeout', () {
      expect(AppConfig.requestTimeout, greaterThan(Duration.zero));
    });

    test('detects cleartext local API URLs', () {
      expect(AppConfig.usesCleartextLocalApi, isTrue);
    });
  });
}
