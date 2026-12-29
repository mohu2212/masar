import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/constants/app_translation_keys.dart';
import 'package:masar/core/data/remote/dio_error_mapper.dart';
import 'package:masar/core/errors/exceptions.dart';

void main() {
  final request = RequestOptions(path: 'route');

  AppException map(DioExceptionType type, {int? status, Object? cause}) {
    return DioErrorMapper.map(
      DioException(
        requestOptions: request,
        type: type,
        error: cause,
        response: status == null
            ? null
            : Response<void>(requestOptions: request, statusCode: status),
      ),
    );
  }

  test('every type of failure is mapped', () {
    for (final type in DioExceptionType.values) {
      expect(map(type).message.key, startsWith('errors.'), reason: type.name);
    }
  });

  test('every timeout is a slow network', () {
    for (final type in const [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.transformTimeout,
    ]) {
      final exception = map(type);

      expect(exception, isA<NetworkException>(), reason: type.name);
      expect(exception.message.key, AppTranslationKeys.errorTimeout);
    }
  });

  test('no connection, before or during the request, is a network error', () {
    final refused = map(DioExceptionType.connectionError);
    final dropped = map(
      DioExceptionType.unknown,
      cause: const SocketException('reset by peer'),
    );

    for (final exception in [refused, dropped]) {
      expect(exception, isA<NetworkException>());
      expect(exception.message.key, AppTranslationKeys.errorNoInternet);
    }
  });

  group('an answer with an error status', () {
    const messages = {
      429: AppTranslationKeys.errorBusy,
      503: AppTranslationKeys.errorBusy,
      504: AppTranslationKeys.errorTimeout,
      500: AppTranslationKeys.errorRouteUnavailable,
      404: AppTranslationKeys.errorRouteUnavailable,
    };
    for (final MapEntry(key: status, value: key) in messages.entries) {
      test('$status', () {
        final exception = map(DioExceptionType.badResponse, status: status);

        expect(exception, isA<ServerException>());
        expect(exception.message.key, key);
      });
    }
  });
}
