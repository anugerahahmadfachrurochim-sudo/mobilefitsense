part of 'app_localizations.dart';

// Common text.

const Map<String, String> commonId = {
  'common.app_name': 'FitSense',
  'common.tagline': 'Move smarter. Feel stronger.',
  'common.cancel': 'Batal',
  'common.save': 'Simpan',
  'common.close': 'Tutup',
  'common.connect': 'Hubungkan',
  'common.optional_field': 'Opsional',
};

const Map<String, String> commonEn = {
  'common.app_name': 'FitSense',
  'common.tagline': 'Move smarter. Feel stronger.',
  'common.cancel': 'Cancel',
  'common.save': 'Save',
  'common.close': 'Close',
  'common.connect': 'Connect',
  'common.optional_field': 'Optional',
};

extension CommonText on AppLocalizations {
  String get appName => _text('common.app_name', commonId, commonEn);
  String get tagline => _text('common.tagline', commonId, commonEn);
  String get cancel => _text('common.cancel', commonId, commonEn);
  String get save => _text('common.save', commonId, commonEn);
  String get close => _text('common.close', commonId, commonEn);
  String get connect => _text('common.connect', commonId, commonEn);
  String get optionalField =>
      _text('common.optional_field', commonId, commonEn);
}
