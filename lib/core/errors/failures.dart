import 'package:equatable/equatable.dart';

import '../constants/app_translation_keys.dart';
import 'app_message.dart';

/// A failed operation as the domain and the UI see it.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final AppMessage message;

  @override
  List<Object?> get props => [message];
}

/// The server answered, but not with something usable.
final class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

/// No connection, or no answer in time.
final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = const AppMessage(AppTranslationKeys.errorNoInternet),
  ]);
}

/// The trip opened, but the captain never reported a position.
final class NoAnswerFailure extends Failure {
  const NoAnswerFailure([
    super.message = const AppMessage(AppTranslationKeys.errorTripUnavailable),
  ]);
}

/// A bug or an unexpected payload. Already logged where it was caught.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([
    super.message = const AppMessage(AppTranslationKeys.errorUnknown),
  ]);
}
