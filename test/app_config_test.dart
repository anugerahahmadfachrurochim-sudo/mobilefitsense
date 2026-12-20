import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('defaults to the host that reaches the local backend', () {
      final expected =
          !kIsWeb && defaultTargetPlatform == TargetPlatform.android
          ? 'http://10.0.2.2:8081'
          : 'http://localhost:8081';
      expect(AppConfig.apiBaseUrl, expected);
    });

    test('exposes a positive request timeout', () {
      expect(AppConfig.requestTimeout, greaterThan(Duration.zero));
    });

    test('detects cleartext local API URLs', () {
      expect(AppConfig.usesCleartextLocalApi, isTrue);
    });
  });
}
