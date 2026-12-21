part of 'app_localizations.dart';

// Auth text.

const Map<String, String> authId = {
  'auth.connecting': 'Menghubungkan...',
  'auth.google_account_unavailable': 'Akun Google tidak dapat dibaca.',
  'auth.login_failed': 'Login gagal. Silakan coba lagi.',
  'auth.login_network_failed': 'Login gagal. Periksa koneksi internet kamu.',
};

const Map<String, String> authEn = {
  'auth.connecting': 'Connecting...',
  'auth.google_account_unavailable': 'Your Google account could not be read.',
  'auth.login_failed': 'Login failed. Please try again.',
  'auth.login_network_failed': 'Login failed. Check your internet connection.',
};

extension AuthText on AppLocalizations {
  String get connecting => _text('auth.connecting', authId, authEn);
  String get googleAccountUnavailable =>
      _text('auth.google_account_unavailable', authId, authEn);
  String get loginFailed => _text('auth.login_failed', authId, authEn);
  String get loginNetworkFailed =>
      _text('auth.login_network_failed', authId, authEn);
}
