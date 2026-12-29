import 'dart:typed_data';

import 'package:dio/dio.dart';

class StubResponse {
  const StubResponse(this.body, {this.status = 200});

  final String body;
  final int status;
}

/// Answers Dio without a network.
class StubHttpAdapter implements HttpClientAdapter {
  StubHttpAdapter(this.answer);

  StubResponse Function(RequestOptions options) answer;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final response = answer(options);
    return ResponseBody.fromString(
      response.body,
      response.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
