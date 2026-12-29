import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/data/remote/minimum_interval_interceptor.dart';

import '../../../helpers/stub_http_adapter.dart';

void main() {
  /// Records when each request really leaves, in seconds from the start.
  void sending(void Function(FakeAsync time, Dio dio, List<String> sent) body) {
    fakeAsync((time) {
      final sent = <String>[];
      final clock = time.getClock(DateTime(2026));
      final dio = Dio()
        ..httpClientAdapter = StubHttpAdapter((options) {
          sent.add('${options.path} @${time.elapsed.inMilliseconds}');
          return const StubResponse('{}');
        })
        ..interceptors.add(MinimumIntervalInterceptor(now: clock.now));

      body(time, dio, sent);
    });
  }

  test('requests leave one second apart', () {
    sending((time, dio, sent) {
      unawaited(dio.get<void>('/a'));
      unawaited(dio.get<void>('/b'));
      unawaited(dio.get<void>('/c'));
      time.elapse(const Duration(seconds: 5));

      expect(sent, ['/a @0', '/b @1000', '/c @2000']);
    });
  });

  test('a request cancelled while waiting does not use up a turn', () {
    sending((time, dio, sent) {
      final superseded = CancelToken();
      unawaited(dio.get<void>('/a'));
      unawaited(
        dio
            .get<void>('/old', cancelToken: superseded)
            .then((_) {}, onError: (_) {}),
      );
      time.elapse(const Duration(milliseconds: 300));
      superseded.cancel();
      unawaited(dio.get<void>('/new'));
      time.elapse(const Duration(seconds: 5));

      expect(sent, ['/a @0', '/new @1000']);
    });
  });

  test('a quiet client does not wait', () {
    sending((time, dio, sent) {
      unawaited(dio.get<void>('/a'));
      time.elapse(const Duration(seconds: 3));
      unawaited(dio.get<void>('/b'));
      time.elapse(Duration.zero);

      expect(sent, ['/a @0', '/b @3000']);
    });
  });
}
