import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobile/data/services/saved_accounts_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('saved accounts persist, dedupe, and remove', () async {
    SharedPreferences.setMockInitialValues({});
    final service = SavedAccountsService();

    expect(await service.load(), isEmpty);

    await service.add(const SavedAccount(uid: 'u1', email: 'one@example.com'));
    var accounts = await service.add(
      const SavedAccount(uid: 'u2', email: 'two@example.com'),
    );
    expect(accounts.length, 2);
    expect(accounts.first.uid, 'u2');

    // Adding the same uid replaces instead of duplicating.
    accounts = await service.add(
      const SavedAccount(uid: 'u1', email: 'one-new@example.com'),
    );
    expect(accounts.length, 2);
    expect(accounts.first.email, 'one-new@example.com');

    accounts = await service.remove('u2');
    expect(accounts.map((account) => account.uid), ['u1']);

    // Round-trips through storage.
    final reloaded = await service.load();
    expect(reloaded.single.uid, 'u1');
  });
}
