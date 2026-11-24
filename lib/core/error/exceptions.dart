class ServerException implements Exception {
  const ServerException([this.message = 'Something went wrong. Try again.']);
  final String message;
}

class NetworkException implements Exception {
  const NetworkException([this.message = 'No internet connection']);
  final String message;
}

class UnauthorizedException implements Exception {
  const UnauthorizedException(
      [this.message = 'Wrong username or password']);
  final String message;
}