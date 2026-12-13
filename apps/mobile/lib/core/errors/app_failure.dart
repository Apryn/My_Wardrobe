sealed class AppFailure implements Exception {
  const AppFailure(this.message, {this.code, this.cause});

  final String message;
  final String? code;
  final Object? cause;

  @override
  String toString() => '$runtimeType(code: $code, message: $message)';
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure(super.message, {super.code, super.cause});
}

final class AuthFailure extends AppFailure {
  const AuthFailure(super.message, {super.code, super.cause});
}

final class DatabaseFailure extends AppFailure {
  const DatabaseFailure(super.message, {super.code, super.cause});
}

final class MediaValidationFailure extends AppFailure {
  const MediaValidationFailure(super.message, {super.code, super.cause});
}

final class SyncFailure extends AppFailure {
  const SyncFailure(super.message, {super.code, super.cause});
}

final class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure(super.message, {super.code, super.cause});
}
