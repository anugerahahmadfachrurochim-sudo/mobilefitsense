import 'package:firebase_auth/firebase_auth.dart';

/// Reads the Google account details that Firebase sometimes leaves on the
/// provider entry instead of the top-level user.
class AccountIdentity {
  const AccountIdentity._();

  static String email(User? user) {
    final direct = _read(() => user?.email);
    if (direct != null && direct.isNotEmpty) return direct;
    for (final info in _providers(user)) {
      final value = _read(() => info.email);
      if (value != null && value.isNotEmpty) return value;
    }
    return '';
  }

  static String? photoUrl(User? user) {
    final direct = _read(() => user?.photoURL);
    if (direct != null && direct.isNotEmpty) return direct;
    for (final info in _providers(user)) {
      final value = _read(() => info.photoURL);
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }

  static String displayName(User? user) {
    final direct = _read(() => user?.displayName);
    if (direct != null && direct.isNotEmpty) return direct;
    for (final info in _providers(user)) {
      final value = _read(() => info.displayName);
      if (value != null && value.isNotEmpty) return value;
    }
    return '';
  }

  static List<UserInfo> _providers(User? user) {
    try {
      return user?.providerData ?? const <UserInfo>[];
    } catch (_) {
      // Test doubles and partially implemented User subclasses may not expose
      // providerData; the top-level fields are enough in that case.
      return const <UserInfo>[];
    }
  }

  static T? _read<T>(T? Function() read) {
    try {
      return read();
    } catch (_) {
      return null;
    }
  }
}
