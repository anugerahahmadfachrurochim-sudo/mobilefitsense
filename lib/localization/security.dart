part of 'app_localizations.dart';

// Security pages text.

const Map<String, String> securityId = {
  'security.private_device_title': 'Perangkat pribadi',
  'security.private_device_body':
      'Aktifkan kunci layar dan jangan menyimpan sesi pada perangkat yang dipakai bersama.',
  'security.secure_session_title': 'Sesi yang aman',
  'security.secure_session_body':
      'Keluar dari akun setelah menggunakan perangkat umum atau setelah meminjamkan perangkat.',
  'security.current_device': 'Perangkat ini',
  'security.platform': 'Platform',
  'security.ip_address': 'Alamat IP',
  'security.last_seen': 'Terakhir aktif',
  'security.revoke': 'Cabut sesi',
  'security.revoke_confirm':
      'Cabut sesi ini? Perangkat itu harus masuk lagi.',
  'security.session_revoked': 'Sesi dicabut.',
  'security.no_sessions': 'Belum ada sesi tercatat.',
  'security.sign_out': 'Keluar dari akun',
  'security.session_detail': 'Detail sesi',
  'security.session_created': 'Dibuat',
};

const Map<String, String> securityEn = {
  'security.private_device_title': 'Private device',
  'security.private_device_body':
      'Turn on screen lock and never keep a session on a shared device.',
  'security.secure_session_title': 'Secure session',
  'security.secure_session_body':
      'Sign out after using a public device or lending yours.',
  'security.current_device': 'This device',
  'security.platform': 'Platform',
  'security.ip_address': 'IP address',
  'security.last_seen': 'Last active',
  'security.revoke': 'Revoke session',
  'security.revoke_confirm':
      'Revoke this session? That device will have to sign in again.',
  'security.session_revoked': 'Session revoked.',
  'security.no_sessions': 'No sessions recorded yet.',
  'security.sign_out': 'Sign out',
  'security.session_detail': 'Session details',
  'security.session_created': 'Created',
};

extension SecurityText on AppLocalizations {
  String get privateDeviceTitle =>
      _text('security.private_device_title', securityId, securityEn);
  String get privateDeviceBody =>
      _text('security.private_device_body', securityId, securityEn);
  String get secureSessionTitle =>
      _text('security.secure_session_title', securityId, securityEn);
  String get secureSessionBody =>
      _text('security.secure_session_body', securityId, securityEn);
  String get currentDevice =>
      _text('security.current_device', securityId, securityEn);
  String get securityPlatform =>
      _text('security.platform', securityId, securityEn);
  String get ipAddress => _text('security.ip_address', securityId, securityEn);
  String get lastSeen => _text('security.last_seen', securityId, securityEn);
  String get revokeSession =>
      _text('security.revoke', securityId, securityEn);
  String get revokeConfirm =>
      _text('security.revoke_confirm', securityId, securityEn);
  String get sessionRevoked =>
      _text('security.session_revoked', securityId, securityEn);
  String get noSessions => _text('security.no_sessions', securityId, securityEn);
  String get securitySignOut =>
      _text('security.sign_out', securityId, securityEn);
  String get securitySessionDetail =>
      _text('security.session_detail', securityId, securityEn);
  String get sessionCreated =>
      _text('security.session_created', securityId, securityEn);
}
