import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/constants/app_translation_keys.dart';
import 'package:masar/core/errors/app_message.dart';
import 'package:masar/core/errors/either_stream.dart';
import 'package:masar/core/errors/exceptions.dart';
import 'package:masar/core/errors/failures.dart';
import 'package:masar/core/errors/safe_call.dart';

void main() {
  const busy = AppMessage(AppTranslationKeys.errorBusy);

  group('safeCall', () {
    test('returns the value', () async {
      expect(await safeCall(() async => 7), const Right<Failure, int>(7));
    });

    test('keeps the message of a known error', () async {
      final result = await safeCall<int>(
        () async => throw const ServerException(busy),
      );

      expect(result.left, const ServerFailure(busy));
    });

    test('turns a bug into an unexpected failure', () async {
      final result = await safeCall<int>(() async => throw StateError('bug'));

      expect(result.left, const UnexpectedFailure());
    });
  });

  group('toEither', () {
    test('an error becomes a value and the stream goes on', () async {
      final source = StreamController<int>();
      final results = source.stream.toEither((value) => value * 2).toList();

      source
        ..add(1)
        ..addError(const NetworkException())
        ..add(2);
      await source.close();

      expect(await results, const [
        Right<Failure, int>(2),
        Left<Failure, int>(NetworkFailure()),
        Right<Failure, int>(4),
      ]);
    });

    test('a value that cannot be converted becomes a failure', () async {
      final results = await Stream.value('x').toEither(int.parse).toList();

      expect(results.single.left, const UnexpectedFailure());
    });
  });
}
