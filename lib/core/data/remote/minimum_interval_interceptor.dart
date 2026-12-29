import 'package:dio/dio.dart';

/// Spaces requests out, because the routing server is shared by everyone.
///
/// A request takes its turn only when it is really sent. One that was
/// cancelled while waiting costs the next one nothing.
class MinimumIntervalInterceptor extends Interceptor {
  MinimumIntervalInterceptor({
    this.interval = const Duration(seconds: 1),
    this._now = DateTime.now,
  });

  final Duration interval;
  final DateTime Function() _now;

  DateTime? _lastSentAt;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    var wait = _timeToNextTurn();
    while (wait > Duration.zero) {
      await Future<void>.delayed(wait);
      if (options.cancelToken?.cancelError case final cancelled?) {
        return handler.reject(cancelled);
      }
      wait = _timeToNextTurn();
    }
    _lastSentAt = _now();
    handler.next(options);
  }

  Duration _timeToNextTurn() {
    final lastSentAt = _lastSentAt;
    if (lastSentAt == null) return Duration.zero;
    return interval - _now().difference(lastSentAt);
  }
}
