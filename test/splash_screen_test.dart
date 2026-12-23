import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/authentication/screens/splash_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('splash shows the brand foreground logo', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, const AssetImage('assets/logo/logo-foreground.png'));

    // Dispose before the splash timer elapses so it does not navigate away.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  });

  test('splash logo asset is bundled', () async {
    final data = await rootBundle.load('assets/logo/logo-foreground.png');
    expect(data.lengthInBytes, greaterThan(0));
  });
}
