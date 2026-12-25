part of 'app_localizations.dart';

// Appearance text.

const Map<String, String> appearanceId = {
  'appearance.appearance': 'Tampilan',
  'appearance.appearance_description':
      'Pilih tampilan FitSense di perangkat ini.',
  'appearance.follow_system': 'Mengikuti tema ponsel secara otomatis',
  'appearance.system': 'System',
  'appearance.light': 'Light',
  'appearance.night': 'Night',
};

const Map<String, String> appearanceEn = {
  'appearance.appearance': 'Appearance',
  'appearance.appearance_description':
      'Choose how FitSense looks on this device.',
  'appearance.follow_system': 'Automatically follows your phone theme',
  'appearance.system': 'System',
  'appearance.light': 'Light',
  'appearance.night': 'Night',
};

extension AppearanceText on AppLocalizations {
  String get appearance =>
      _text('appearance.appearance', appearanceId, appearanceEn);
  String get appearanceDescription =>
      _text('appearance.appearance_description', appearanceId, appearanceEn);
  String get followSystem =>
      _text('appearance.follow_system', appearanceId, appearanceEn);
  String get system => _text('appearance.system', appearanceId, appearanceEn);
  String get light => _text('appearance.light', appearanceId, appearanceEn);
  String get night => _text('appearance.night', appearanceId, appearanceEn);
  String get themeSystem => system;
  String get themeLight => light;
  String get themeNight => night;
}
