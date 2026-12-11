import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/localization/app_localizations.dart';

void main() {
  test('FitSense supports Indonesian and English product copy', () {
    expect(AppLocalizations(const Locale('id')).appName, 'FitSense');
    expect(AppLocalizations(const Locale('id')).today, 'Hari ini');
    expect(AppLocalizations(const Locale('en')).today, 'Today');
    expect(AppLocalizations(const Locale('en')).appearance, 'Appearance');
  });

  test('fitness activity labels are localized in both supported languages', () {
    final id = AppLocalizations(const Locale('id'));
    final en = AppLocalizations(const Locale('en'));

    expect(id.walking, 'Jalan kaki');
    expect(en.walking, 'Walking');
    expect(id.running, 'Lari');
    expect(en.running, 'Running');
    expect(id.symptomsCount(2), '2 gejala');
    expect(en.symptomsCount(2), '2 symptoms');
  });
}
