import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/common/widgets/profile_avatar.dart';
import 'package:mobile/features/personalization/models/profile_models.dart';

void main() {
  // 1x1 transparent PNG.
  const png =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk'
      '+A8AAQUBAScY42YAAAAASUVORK5CYII=';

  test('profile draft keeps the avatar through JSON', () {
    final draft = ProfileDraft.fromJson({
      'firstName': 'Fit',
      'avatarUrl': 'data:image/png;base64,$png',
    });

    expect(draft.avatarUrl, 'data:image/png;base64,$png');
    expect(draft.toJson()['avatarUrl'], 'data:image/png;base64,$png');
  });

  test('avatar images accept https URLs and reject unknown values', () {
    expect(
      profileAvatarImage('https://example.test/avatar.png'),
      isA<NetworkImage>(),
    );
    expect(profileAvatarImage('not-an-avatar'), isNull);
    expect(profileAvatarImage('data:image/png;base64,%%%'), isNull);
    expect(profileAvatarImage(''), isNull);
  });

  testWidgets('profile avatar renders a backend data URI', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ProfileAvatar(
          avatarUrl: 'data:image/png;base64,$png',
          radius: 20,
        ),
      ),
    );

    final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
    expect(avatar.backgroundImage, isA<MemoryImage>());
  });

  testWidgets('profile avatar falls back to an icon without a photo', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileAvatar(radius: 20)));

    final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
    expect(avatar.backgroundImage, isNull);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
  });
}
