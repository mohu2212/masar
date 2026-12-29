import 'dart:async';

import 'package:either_dart/either.dart';

import '../utils/app_logger.dart';
import 'exceptions.dart';
import 'failures.dart';

extension EitherStreamX<T> on Stream<T> {
  /// Maps data to `Right` and errors to `Left`, and keeps the stream alive.
  ///
  /// `handleError` cannot do this: it ignores the value its callback returns,
  /// so the error would vanish and the screen would wait forever.
  Stream<Either<Failure, R>> toEither<R>(R Function(T data) convert) {
    return transform(
      StreamTransformer<T, Either<Failure, R>>.fromHandlers(
        handleData: (data, sink) {
          try {
            sink.add(Right(convert(data)));
          } catch (error, stackTrace) {
            sink.add(Left(_toFailure(error, stackTrace)));
          }
        },
        handleError: (error, stackTrace, sink) {
          sink.add(Left(_toFailure(error, stackTrace)));
        },
      ),
    );
  }
}

Failure _toFailure(Object error, StackTrace stackTrace) {
  if (error is AppException) return error.toFailure();
  AppLogger.error(
    'Unexpected stream error',
    error: error,
    stackTrace: stackTrace,
  );
  return const UnexpectedFailure();
}
