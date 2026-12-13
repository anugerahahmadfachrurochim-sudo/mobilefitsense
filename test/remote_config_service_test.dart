import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/services/remote_config_service.dart';

void main() {
  test('mengembalikan nilai default sebelum diinisialisasi', () {
    final service = RemoteConfigService();

    expect(service.isInitialized, isFalse);
    expect(service.maintenanceMode, isFalse);
    expect(service.supportEmail, 'support@fitsense.app');
    expect(service.healthSyncEnabled, isTrue);
    expect(service.getBool('parameter_tidak_dikenal'), isFalse);
    expect(service.getString('parameter_tidak_dikenal'), isEmpty);
  });
}
