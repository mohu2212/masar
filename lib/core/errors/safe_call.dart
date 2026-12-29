import 'package:either_dart/either.dart';

import '../utils/app_logger.dart';
import 'exceptions.dart';
import 'failures.dart';

/// Runs a data-layer operation and turns every outcome into an [Either].
///
/// This is the only place with a catch-all: a malformed payload or a plugin
/// error is logged here and reaches the UI as an [UnexpectedFailure].
Future<Either<Failure, T>> safeCall<T>(Future<T> Function() action) async {
  try {
    return Right(await action());
  } on AppException catch (exception) {
    return Left(exception.toFailure());
  } catch (error, stackTrace) {
    AppLogger.error(
      'Unexpected error in the data layer',
      error: error,
      stackTrace: stackTrace,
    );
    return const Left(UnexpectedFailure());
  }
}
