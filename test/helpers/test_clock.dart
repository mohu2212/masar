import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

/// A clock that moves only when a test says so.
///
/// `fakeAsync` alone is not enough for a BLoC with `restartable()`: it waits
/// for a cancelled subscription, and that future lives outside the fake zone.
/// Letting the real event queue run between two steps covers both.
class TestClock {
  final _time = FakeAsync(initialTime: DateTime(2026, 12, 28, 16, 20));

  DateTime now() => DateTime(2026, 12, 28, 16, 20).add(_time.elapsed);

  /// Timers created by [body], now or later, belong to this clock.
  T run<T>(T Function() body) => _time.run((_) => body());

  /// Lets everything that is due happen, without moving the clock.
  Future<void> settle() async {
    for (var i = 0; i < 3; i++) {
      _time.flushMicrotasks();
      await pumpEventQueue(times: 5);
    }
  }

  Future<void> pass(Duration duration) async {
    await settle();
    _time.elapse(duration);
    await settle();
  }
}
