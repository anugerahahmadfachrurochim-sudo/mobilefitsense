part of 'app_localizations.dart';

// Auth text.

const Map<String, String> authId = {
  'auth.connecting': 'Menghubungkan...',
  'auth.google_account_unavailable': 'Akun Google tidak dapat dibaca.',
  'auth.login_failed': 'Login gagal. Silakan coba lagi.',
  'auth.login_network_failed': 'Login gagal. Periksa koneksi internet kamu.',
  'auth.google_sheet_title': 'Masuk dengan Google',
  'auth.google_sheet_description': 'Pilih cara masuk yang kamu mau.',
  'auth.google_browser': 'Buka di browser',
  'auth.google_browser_hint': 'Muncul dari bawah sebagai sheet OAuth',
  'auth.google_device': 'Pilih akun di perangkat',
  'auth.google_device_hint': 'Dialog akun bawaan Google',
};

const Map<String, String> authEn = {
  'auth.connecting': 'Connecting...',
  'auth.google_account_unavailable': 'Your Google account could not be read.',
  'auth.login_failed': 'Login failed. Please try again.',
  'auth.login_network_failed': 'Login failed. Check your internet connection.',
  'auth.google_sheet_title': 'Sign in with Google',
  'auth.google_sheet_description': 'Choose how you want to sign in.',
  'auth.google_browser': 'Open in browser',
  'auth.google_browser_hint': 'Slides up from the bottom as an OAuth sheet',
  'auth.google_device': 'Pick a device account',
  'auth.google_device_hint': 'Google’s native account dialog',
};

extension AuthText on AppLocalizations {
  String get connecting => _text('auth.connecting', authId, authEn);
  String get googleAccountUnavailable =>
      _text('auth.google_account_unavailable', authId, authEn);
  String get loginFailed => _text('auth.login_failed', authId, authEn);
  String get loginNetworkFailed =>
      _text('auth.login_network_failed', authId, authEn);
  String get googleSheetTitle =>
      _text('auth.google_sheet_title', authId, authEn);
  String get googleSheetDescription =>
      _text('auth.google_sheet_description', authId, authEn);
  String get googleBrowser => _text('auth.google_browser', authId, authEn);
  String get googleBrowserHint =>
      _text('auth.google_browser_hint', authId, authEn);
  String get googleDevice => _text('auth.google_device', authId, authEn);
  String get googleDeviceHint =>
      _text('auth.google_device_hint', authId, authEn);
}
