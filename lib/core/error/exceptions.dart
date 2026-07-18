/// Exceptions thrown by infrastructure implementations before they are mapped
/// to domain-level [Failure] values.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class ServerException extends AppException {
  const ServerException(super.message);
}

class AuthException extends AppException {
  const AuthException(super.message);
}

class NetworkException extends AppException {
  const NetworkException(super.message);
}

class PermissionException extends AppException {
  const PermissionException(super.message);
}
