import '../../utils/http/api_client.dart';

/// Announces authentication events to the backend, which relays them to
/// Discord. Delivery problems are swallowed: signing in or out must never
/// depend on a notification.
class AuthEventService {
  AuthEventService({required this.apiClient});

  static const timeout = Duration(seconds: 3);

  final ApiClient apiClient;

  Future<void> signIn({String? email, String? displayName}) =>
      _send('sign_in', email: email, displayName: displayName);

  Future<void> signOut({String? email, String? displayName}) =>
      _send('sign_out', email: email, displayName: displayName);

  Future<void> _send(String event, {String? email, String? displayName}) async {
    try {
      await apiClient
          .postJson(
            '/api/auth-events',
            body: {
              'event': event,
              if (email != null && email.isNotEmpty) 'email': email,
              if (displayName != null && displayName.isNotEmpty)
                'displayName': displayName,
            },
          )
          .timeout(timeout, onTimeout: () => const <String, dynamic>{});
    } catch (_) {
      // Keep authentication independent from Discord delivery.
    }
  }
}
