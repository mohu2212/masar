import 'dart:io';

import 'package:dio/dio.dart';

import '../../constants/app_translation_keys.dart';
import '../../errors/app_message.dart';
import '../../errors/exceptions.dart';

/// Turns every way a request can fail into an [AppException].
abstract final class DioErrorMapper {
  static AppException map(DioException error) {
    // Exhaustive on purpose: a type added by a Dio update must be mapped.
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => const NetworkException(
        AppMessage(AppTranslationKeys.errorTimeout),
      ),
      DioExceptionType.connectionError => const NetworkException(),
      DioExceptionType.badResponse => _fromStatus(error.response?.statusCode),
      // The connection dropped in the middle of the request.
      DioExceptionType.unknown
          when error.error is SocketException || error.error is HttpException =>
        const NetworkException(),
      // A superseded request ends here too. Nobody is waiting for it.
      DioExceptionType.badCertificate ||
      DioExceptionType.cancel ||
      DioExceptionType.unknown => const ServerException(
        AppMessage(AppTranslationKeys.errorUnknown),
      ),
    };
  }

  static AppException _fromStatus(int? status) {
    return ServerException(
      AppMessage(switch (status) {
        429 || 503 => AppTranslationKeys.errorBusy,
        504 => AppTranslationKeys.errorTimeout,
        _ => AppTranslationKeys.errorRouteUnavailable,
      }),
    );
  }
}
