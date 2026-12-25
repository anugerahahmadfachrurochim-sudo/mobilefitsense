part of 'app_localizations.dart';

// States text.

const Map<String, String> statesId = {
  'states.home_load_failed_title': 'Gagal memuat beranda',
  'states.load_failed_title': 'Gagal memuat data',
  'states.load_failed_message': 'Periksa koneksi internetmu, lalu coba lagi.',
  'states.retry': 'Coba lagi',
  'states.invalid_number': 'Masukkan angka yang valid',
  'states.invalid_number_input': 'Angka tidak valid',
};

const Map<String, String> statesEn = {
  'states.home_load_failed_title': 'Could not load home',
  'states.load_failed_title': 'Could not load data',
  'states.load_failed_message': 'Check your connection and try again.',
  'states.retry': 'Retry',
  'states.invalid_number': 'Enter a valid number',
  'states.invalid_number_input': 'Enter a valid number',
};

extension StatesText on AppLocalizations {
  String get homeLoadFailedTitle =>
      _text('states.home_load_failed_title', statesId, statesEn);
  String get loadFailedTitle =>
      _text('states.load_failed_title', statesId, statesEn);
  String get loadFailedMessage =>
      _text('states.load_failed_message', statesId, statesEn);
  String get retry => _text('states.retry', statesId, statesEn);
  String get invalidNumber =>
      _text('states.invalid_number', statesId, statesEn);
  String get invalidNumberInput =>
      _text('states.invalid_number_input', statesId, statesEn);
}
