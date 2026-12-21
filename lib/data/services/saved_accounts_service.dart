import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// One signed-in account remembered on this device.
class SavedAccount {
  const SavedAccount({
    required this.uid,
    this.email = '',
    this.displayName = '',
    this.photoUrl = '',
  });

  final String uid;
  final String email;
  final String displayName;
  final String photoUrl;

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'email': email,
    'displayName': displayName,
    'photoUrl': photoUrl,
  };

  factory SavedAccount.fromJson(Map<String, dynamic> json) => SavedAccount(
    uid: json['uid'] as String? ?? '',
    email: json['email'] as String? ?? '',
    displayName: json['displayName'] as String? ?? '',
    photoUrl: json['photoUrl'] as String? ?? '',
  );
}

/// Persists the list of accounts the user added on this device so the profile
/// tab can offer "add account" and quick switching.
class SavedAccountsService {
  static const storageKey = 'fitsense_saved_accounts';

  Future<List<SavedAccount>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((item) => SavedAccount.fromJson(Map<String, dynamic>.from(item)))
          .where((account) => account.uid.isNotEmpty)
          .toList(growable: false);
    } on FormatException {
      return const [];
    }
  }

  Future<List<SavedAccount>> add(SavedAccount account) async {
    final accounts = [
      account,
      ...(await load()).where((item) => item.uid != account.uid),
    ];
    await _save(accounts);
    return accounts;
  }

  Future<List<SavedAccount>> remove(String uid) async {
    final accounts = [
      for (final item in await load())
        if (item.uid != uid) item,
    ];
    await _save(accounts);
    return accounts;
  }

  Future<void> _save(List<SavedAccount> accounts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      storageKey,
      jsonEncode([for (final account in accounts) account.toJson()]),
    );
  }
}
