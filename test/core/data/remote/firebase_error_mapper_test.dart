import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/constants/app_translation_keys.dart';
import 'package:masar/core/data/remote/firebase_error_mapper.dart';
import 'package:masar/core/errors/exceptions.dart';

void main() {
  FirebaseException error(String code) =>
      FirebaseException(plugin: 'firebase_database', code: code);

  test('a lost network is told apart from a refusal', () {
    for (final code in [
      'network-request-failed',
      'network-error',
      'disconnected',
      'unavailable',
    ]) {
      expect(
        FirebaseErrorMapper.map(error(code)),
        isA<NetworkException>(),
        reason: code,
      );
    }
    for (final code in ['permission-denied', 'unknown', 'something-new']) {
      final exception = FirebaseErrorMapper.map(error(code));

      expect(exception, isA<ServerException>(), reason: code);
      expect(exception.message.key, AppTranslationKeys.errorTripUnavailable);
    }
  });

  test('too many sign-ins ask the rider to wait', () {
    final exception = FirebaseErrorMapper.map(error('too-many-requests'));

    expect(exception.message.key, AppTranslationKeys.errorBusy);
  });

  group('guard', () {
    test('passes the answer on', () async {
      expect(await FirebaseErrorMapper.guard(() async => 7), 7);
    });

    test('maps an error of Firebase', () async {
      await expectLater(
        FirebaseErrorMapper.guard<void>(() => throw error('unavailable')),
        throwsA(isA<NetworkException>()),
      );
    });

    // Offline, a write neither completes nor fails.
    test('gives up on an operation that never ends', () {
      fakeAsync((time) {
        Object? caught;
        FirebaseErrorMapper.guard(() => Completer<void>().future)
            .onError<Object>((error, _) => caught = error);

        time.elapse(const Duration(seconds: 9));
        expect(caught, isNull);

        time.elapse(const Duration(seconds: 1));
        expect(
          caught,
          isA<NetworkException>().having(
            (exception) => exception.message.key,
            'message',
            AppTranslationKeys.errorTimeout,
          ),
        );
      });
    });
  });
}
