import 'package:dio/dio.dart';

import '../../utils/app_logger.dart';

/// Logs the outcome of each request, without the address.
///
/// Dio's own logger prints the full URL, and here the URL is made of the
/// places somebody chose.
class RequestLogInterceptor extends Interceptor {
  static const _name = 'network';

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    AppLogger.debug(
      '${_service(response.requestOptions)} ${response.statusCode}',
      name: _name,
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.debug(
      '${_service(err.requestOptions)} failed: ${err.type.name}',
      name: _name,
    );
    handler.next(err);
  }

  static String _service(RequestOptions options) =>
      options.path.split('/').first;
}
