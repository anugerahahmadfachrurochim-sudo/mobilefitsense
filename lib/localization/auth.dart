part of 'app_localizations.dart';

// Auth text.

const Map<String, String> authId = {
  'auth.auth_title': 'Selamat datang kembali',
  'auth.auth_subtitle': 'Masuk untuk melanjutkan perjalanan fitness-mu.',
  'auth.connecting': 'Menghubungkan...',
  'auth.terms_notice':
      'Dengan melanjutkan, kamu menyetujui Terms dan Privacy Policy kami.',
  'auth.google_account_unavailable': 'Akun Google tidak dapat dibaca.',
  'auth.login_failed': 'Login gagal. Silakan coba lagi.',
  'auth.login_network_failed': 'Login gagal. Periksa koneksi internet kamu.',
};

const Map<String, String> authEn = {
  'auth.auth_title': 'Welcome back',
  'auth.auth_subtitle': 'Sign in to continue your fitness journey.',
  'auth.connecting': 'Connecting...',
  'auth.terms_notice':
      'By continuing, you agree to our Terms and Privacy Policy.',
  'auth.google_account_unavailable': 'Your Google account could not be read.',
  'auth.login_failed': 'Login failed. Please try again.',
  'auth.login_network_failed': 'Login failed. Check your internet connection.',
};

extension AuthText on AppLocalizations {
  String get authTitle => _text('auth.auth_title', authId, authEn);
  String get authSubtitle => _text('auth.auth_subtitle', authId, authEn);
  String get connecting => _text('auth.connecting', authId, authEn);
  String get termsNotice => _text('auth.terms_notice', authId, authEn);
  String get googleAccountUnavailable =>
      _text('auth.google_account_unavailable', authId, authEn);
  String get loginFailed => _text('auth.login_failed', authId, authEn);
  String get loginNetworkFailed =>
      _text('auth.login_network_failed', authId, authEn);
}
