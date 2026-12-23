part of 'app_localizations.dart';

// Support ticket text.

const Map<String, String> supportId = {
  'support.form_title': 'Kirim pesan dukungan',
  'support.category': 'Kategori',
  'support.category_general': 'Umum',
  'support.category_technical': 'Masalah teknis',
  'support.category_data': 'Masalah data',
  'support.category_account': 'Akun & akses',
  'support.subject': 'Subjek',
  'support.message': 'Pesan',
  'support.subject_hint': 'Ringkas masalahnya',
  'support.message_hint': 'Ceritakan langkah yang sudah dicoba',
  'support.send': 'Kirim pesan',
  'support.sending': 'Mengirim…',
  'support.sent': 'Pesan dukungan terkirim.',
  'support.failed': 'Pesan gagal dikirim. Coba lagi.',
  'support.subject_required': 'Subjek wajib diisi.',
  'support.message_required': 'Pesan wajib diisi.',
  'support.message_too_short': 'Pesan minimal 10 karakter.',
  'support.diagnostics': 'Diagnostik perangkat',
  'support.platform': 'Platform',
  'support.app_version': 'Versi aplikasi',
  'support.copy_diagnostics': 'Salin diagnostik',
  'support.diagnostics_copied': 'Diagnostik disalin ke clipboard.',
};

const Map<String, String> supportEn = {
  'support.form_title': 'Send a support message',
  'support.category': 'Category',
  'support.category_general': 'General',
  'support.category_technical': 'Technical issue',
  'support.category_data': 'Data issue',
  'support.category_account': 'Account & access',
  'support.subject': 'Subject',
  'support.message': 'Message',
  'support.subject_hint': 'Summarize the problem',
  'support.message_hint': 'Tell us the steps you already tried',
  'support.send': 'Send message',
  'support.sending': 'Sending…',
  'support.sent': 'Support message sent.',
  'support.failed': 'Could not send the message. Try again.',
  'support.subject_required': 'Subject is required.',
  'support.message_required': 'Message is required.',
  'support.message_too_short': 'Message must be at least 10 characters.',
  'support.diagnostics': 'Device diagnostics',
  'support.platform': 'Platform',
  'support.app_version': 'App version',
  'support.copy_diagnostics': 'Copy diagnostics',
  'support.diagnostics_copied': 'Diagnostics copied to clipboard.',
};

extension SupportText on AppLocalizations {
  String get supportFormTitle =>
      _text('support.form_title', supportId, supportEn);
  String get supportCategory => _text('support.category', supportId, supportEn);
  String get supportCategoryGeneral =>
      _text('support.category_general', supportId, supportEn);
  String get supportCategoryTechnical =>
      _text('support.category_technical', supportId, supportEn);
  String get supportCategoryData =>
      _text('support.category_data', supportId, supportEn);
  String get supportCategoryAccount =>
      _text('support.category_account', supportId, supportEn);
  String get supportSubject => _text('support.subject', supportId, supportEn);
  String get supportMessage => _text('support.message', supportId, supportEn);
  String get supportSubjectHint =>
      _text('support.subject_hint', supportId, supportEn);
  String get supportMessageHint =>
      _text('support.message_hint', supportId, supportEn);
  String get supportSend => _text('support.send', supportId, supportEn);
  String get supportSending => _text('support.sending', supportId, supportEn);
  String get supportSent => _text('support.sent', supportId, supportEn);
  String get supportFailed => _text('support.failed', supportId, supportEn);
  String get supportSubjectRequired =>
      _text('support.subject_required', supportId, supportEn);
  String get supportMessageRequired =>
      _text('support.message_required', supportId, supportEn);
  String get supportMessageTooShort =>
      _text('support.message_too_short', supportId, supportEn);
  String get supportDiagnostics =>
      _text('support.diagnostics', supportId, supportEn);
  String get supportPlatform => _text('support.platform', supportId, supportEn);
  String get supportAppVersion =>
      _text('support.app_version', supportId, supportEn);
  String get supportCopyDiagnostics =>
      _text('support.copy_diagnostics', supportId, supportEn);
  String get supportDiagnosticsCopied =>
      _text('support.diagnostics_copied', supportId, supportEn);
}
