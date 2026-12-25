import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mobile/app.dart';
import 'package:mobile/utils/theme/app_theme.dart';

void main() {
  testWidgets('system theme mode follows the OS brightness', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const FitSenseApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pump(const Duration(milliseconds: 300));

    Brightness brightness() =>
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness;

    expect(brightness(), Brightness.dark);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(brightness(), Brightness.light);
  });

  test('all app bar header titles use 13px text', () {
    expect(FitSenseTheme.darkData.appBarTheme.titleTextStyle?.fontSize, 13);
    expect(FitSenseTheme.data.appBarTheme.titleTextStyle?.fontSize, 13);
  });
}
