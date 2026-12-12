import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/models/app_text.dart';
import '../data/repositories/app_text_repository.dart';
import '../utils/local_storage/local_storage.dart';
import 'app_text_lookup.dart';

/// Holds the backend UI catalog for the current session.
///
/// The catalog is cached under a public storage key because it is the same for
/// every account on the device, unlike user-scoped fitness data. Each applied
/// bundle bumps [revision] so the localization delegate can reload while the
/// bundled fallback still covers offline first launches.
class AppTextStore extends ChangeNotifier implements AppTextLookup {
  AppTextStore({
    required this.repository,
    LocalStorage? storage,
    Future<LocalStorage> Function()? open,
  }) : // Named parameters cannot be private initializing formals.
       // ignore: prefer_initializing_formals
       _storage = storage,
       _open = open ?? LocalStorage.open;

  static const storageKey = 'fitsense_app_text';

  final AppTextRepository repository;

  LocalStorage? _storage;
  final Future<LocalStorage> Function() _open;
  Map<String, AppTextItem> _items = const {};
  int _revision = 0;

  /// Incremented whenever a bundle is applied so `Localizations` reloads.
  int get revision => _revision;

  bool get isEmpty => _items.isEmpty;

  @override
  String? textValue(String key, String languageCode) {
    return _items[key]?.valueFor(languageCode);
  }

  /// Restores the cached catalog, then refreshes it from the backend.
  Future<void> load() async {
    await loadCached();
    await refresh();
  }

  Future<void> loadCached() async {
    try {
      final storage = await _storageInstance();
      final raw = storage.getString(storageKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      final bundle = AppTextBundle.fromJson(Map<String, dynamic>.from(decoded));
      if (bundle.isEmpty) return;
      _apply(bundle);
    } catch (_) {
      // Unreadable cache: keep the bundled fallback.
    }
  }

  Future<void> refresh() async {
    try {
      final bundle = await repository.fetch();
      if (bundle.isEmpty) return;
      _apply(bundle);
      await _save(bundle);
    } catch (_) {
      // Offline or server error: keep cached or bundled text.
    }
  }

  void _apply(AppTextBundle bundle) {
    _items = {for (final item in bundle.items) item.key: item};
    _revision++;
    notifyListeners();
  }

  Future<void> _save(AppTextBundle bundle) async {
    try {
      final storage = await _storageInstance();
      await storage.setString(storageKey, jsonEncode(bundle.toJson()));
    } catch (_) {
      // A failed cache write must not break the running app.
    }
  }

  Future<LocalStorage> _storageInstance() async => _storage ??= await _open();
}
