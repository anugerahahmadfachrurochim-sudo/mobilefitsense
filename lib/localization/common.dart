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
  'common.search': 'Cari',
  'common.no_results': 'Tidak ada hasil',
  'common.copy_email': 'Salin email',
  'common.email_copied': 'Email disalin ke clipboard.',
};

const Map<String, String> commonEn = {
  'common.app_name': 'FitSense',
  'common.tagline': 'Move smarter. Feel stronger.',
  'common.cancel': 'Cancel',
  'common.save': 'Save',
  'common.close': 'Close',
  'common.connect': 'Connect',
  'common.optional_field': 'Optional',
  'common.search': 'Search',
  'common.no_results': 'No results',
  'common.copy_email': 'Copy email',
  'common.email_copied': 'Email copied to clipboard.',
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
  String get search => _text('common.search', commonId, commonEn);
  String get noResults => _text('common.no_results', commonId, commonEn);
  String get copyEmail => _text('common.copy_email', commonId, commonEn);
  String get emailCopied => _text('common.email_copied', commonId, commonEn);
}
