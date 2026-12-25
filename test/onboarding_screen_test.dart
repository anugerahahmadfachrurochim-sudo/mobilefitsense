import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/data/repositories/settings_content_repository.dart';
import 'package:mobile/features/authentication/screens/onboarding_screen.dart';
import 'package:mobile/utils/http/api_client.dart';

void main() {
  testWidgets('onboarding offers the Google button and clickable legal links', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Lanjut dengan Google'), findsOneWidget);
    expect(find.textContaining('Dengan melanjutkan'), findsOneWidget);
    expect(find.textContaining('Syarat & ketentuan'), findsOneWidget);
    expect(find.textContaining('Kebijakan privasi'), findsOneWidget);

    await tester.tapOnText(find.textRange.ofSubstring('Syarat & ketentuan'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(find.textContaining('alat bantu kebugaran'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    await tester.tapOnText(find.textRange.ofSubstring('Kebijakan privasi'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(find.textContaining('data kesehatan'), findsOneWidget);
  });

  testWidgets('onboarding scrolls instead of overflowing on a small phone', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Lanjut dengan Google'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.textContaining('Kebijakan privasi'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Kebijakan privasi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('legal dialogs render the backend-provided documents', (
    tester,
  ) async {
    final repository = SettingsContentRepository(
      apiClient: ApiClient(
        baseUrl: 'https://example.test',
        client: MockClient((request) async {
          expect(request.url.path, '/api/content/settings');
          expect(request.url.queryParameters['page'], 'privacy');
          expect(request.url.queryParameters['locale'], 'id');
          return http.Response(
            jsonEncode({
              'locale': 'id',
              'page': 'privacy',
              'version': 'settings-v1',
              'items': [
                {
                  'key': 'privacy.terms',
                  'page': 'privacy',
                  'section': 'documents',
                  'contentType': 'item',
                  'title': 'Syarat dari server',
                  'subtitle': 'Subjudul dari server',
                  'body': 'Isi syarat dari server.',
                  'points': [
                    {'title': 'Poin pertama', 'body': 'Penjelasan pertama.'},
                    {'title': 'Poin kedua', 'body': 'Penjelasan kedua.'},
                  ],
                  'sortOrder': 40,
                  'version': 'settings-v1',
                },
                {
                  'key': 'privacy.policy',
                  'page': 'privacy',
                  'section': 'documents',
                  'contentType': 'item',
                  'title': 'Privasi dari server',
                  'body': 'Isi privasi dari server.',
                  'points': <dynamic>[],
                  'sortOrder': 30,
                  'version': 'settings-v1',
                },
              ],
            }),
            200,
          );
        }),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: OnboardingScreen(legalContentRepository: repository)),
    );
    await tester.pumpAndSettle();

    await tester.tapOnText(find.textRange.ofSubstring('Syarat & ketentuan'));
    await tester.pumpAndSettle();
    expect(find.text('Syarat dari server'), findsOneWidget);
    expect(find.text('Subjudul dari server'), findsOneWidget);
    expect(find.text('Isi syarat dari server.'), findsOneWidget);
    expect(find.text('1.'), findsOneWidget);
    expect(find.text('Poin pertama'), findsOneWidget);
    expect(find.text('Poin kedua'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    await tester.tapOnText(find.textRange.ofSubstring('Kebijakan privasi'));
    await tester.pumpAndSettle();
    expect(find.text('Privasi dari server'), findsOneWidget);
    expect(find.text('Isi privasi dari server.'), findsOneWidget);
  });
}
