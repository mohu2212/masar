import '../constants/app_translation_keys.dart';
import 'app_message.dart';
import 'failures.dart';

/// Thrown by data sources only. Repositories turn it into a [Failure].
sealed class AppException implements Exception {
  const AppException(this.message);

  final AppMessage message;

  @override
  String toString() => '$runtimeType(${message.key})';
}

final class ServerException extends AppException {
  const ServerException(super.message);
}

final class NetworkException extends AppException {
  const NetworkException([
    super.message = const AppMessage(AppTranslationKeys.errorNoInternet),
  ]);
}

extension AppExceptionMapping on AppException {
  Failure toFailure() => switch (this) {
    ServerException(:final message) => ServerFailure(message),
    NetworkException(:final message) => NetworkFailure(message),
  };
}
