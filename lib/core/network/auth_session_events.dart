import 'dart:async';

/// Broadcasts global auth session events (forced logout after a failed 401
/// refresh, and successful silent JWT access-token refreshes for WebSockets).
class AuthSessionEvents {
  final StreamController<void> _sessionExpiredController =
      StreamController<void>.broadcast();
  final StreamController<String> _tokenRefreshedController =
      StreamController<String>.broadcast();

  Stream<void> get onSessionExpired => _sessionExpiredController.stream;

  Stream<String> get onTokenRefreshed => _tokenRefreshedController.stream;

  void notifySessionExpired() {
    if (!_sessionExpiredController.isClosed) {
      _sessionExpiredController.add(null);
    }
  }

  void notifyTokenRefreshed(String accessToken) {
    if (!_tokenRefreshedController.isClosed) {
      _tokenRefreshedController.add(accessToken);
    }
  }

  void dispose() {
    _sessionExpiredController.close();
    _tokenRefreshedController.close();
  }
}
