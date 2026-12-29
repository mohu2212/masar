import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../config/app_config.dart';
import 'minimum_interval_interceptor.dart';
import 'request_log_interceptor.dart';

/// Builds the HTTP client for the routing server.
abstract final class DioClient {
  static const _timeout = Duration(seconds: 10);

  static Dio create() {
    return Dio(
        BaseOptions(
          baseUrl: AppConfig.routingBaseUrl,
          connectTimeout: _timeout,
          sendTimeout: _timeout,
          receiveTimeout: _timeout,
          headers: const {
            'Accept': 'application/json',
            'User-Agent': AppConfig.userAgent,
          },
        ),
      )
      ..interceptors.addAll([
        MinimumIntervalInterceptor(),
        if (kDebugMode) RequestLogInterceptor(),
      ]);
  }
}
