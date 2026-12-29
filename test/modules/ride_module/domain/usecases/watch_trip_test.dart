import 'package:either_dart/either.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/errors/failures.dart';
import 'package:masar/modules/ride_module/domain/entities/captain_update_entity.dart';
import 'package:masar/modules/ride_module/domain/entities/trip_snapshot_entity.dart';
import 'package:masar/modules/ride_module/domain/usecases/watch_trip.dart';

import '../../../../helpers/fake_trip_repository.dart';
import '../../../../helpers/ride_fixtures.dart';

void main() {
  /// Runs [body] with a watched trip and a clock that moves only on demand.
  void watching(
    void Function(
      FakeAsync time,
      FakeTripRepository feed,
      List<Either<Failure, TripSnapshotEntity>> seen,
      bool Function() isDone,
    )
    body,
  ) {
    fakeAsync((time) {
      final feed = FakeTripRepository();
      final seen = <Either<Failure, TripSnapshotEntity>>[];
      var isDone = false;
      final clock = time.getClock(DateTime(2026, 12, 28, 16, 20));
      final subscription = WatchTrip(feed, now: clock.now)(cornerTrip)
          .listen(seen.add, onDone: () => isDone = true);
      time.flushMicrotasks();

      body(time, feed, seen, () => isDone);

      subscription.cancel();
      time.flushMicrotasks();
      expect(time.pendingTimers, isEmpty, reason: 'a timer was left running');
    });
  }

  test('an update becomes a distance along the route and an estimate', () {
    watching((time, feed, seen, _) {
      feed.report(reportAt(0.5, sequence: 0));
      time.flushMicrotasks();

      final snapshot = seen.single.right;
      expect(snapshot.link, TripLink.live);
      expect(snapshot.distanceAlong, closeTo(cornerPath.length / 2, 1));
      expect(snapshot.progress.remainingMeters, closeTo(1000, 1));
      expect(snapshot.progress.minutesLeft, 5);
      expect(snapshot.receivedAt, DateTime(2026, 12, 28, 16, 20));
    });
  });

  group('stale updates', () {
    test('an older or repeated sequence is dropped', () {
      watching((time, feed, seen, _) {
        feed
          ..report(reportAt(0.4, sequence: 4))
          ..report(reportAt(0.3, sequence: 3))
          ..report(reportAt(0.4, sequence: 4));
        time.flushMicrotasks();

        expect(seen, hasLength(1));
      });
    });

    test('another session is dropped, whatever its sequence', () {
      watching((time, feed, seen, _) {
        feed.report(reportAt(0.9, sequence: 99, sessionId: 'yesterday'));
        time.flushMicrotasks();

        expect(seen, isEmpty);
      });
    });

    test('an old update after a loss does not bring the link back', () {
      watching((time, feed, seen, _) {
        feed.report(reportAt(0.4, sequence: 4));
        time.elapse(const Duration(seconds: 5));
        feed.report(reportAt(0.3, sequence: 3));
        time.flushMicrotasks();

        expect(seen.last.right.link, TripLink.lost);
      });
    });
  });

  group('losing the link', () {
    test('five silent seconds are a loss, four are not', () {
      watching((time, feed, seen, _) {
        feed.report(reportAt(0.4, sequence: 0));

        time.elapse(const Duration(seconds: 4));
        expect(seen, hasLength(1));

        time.elapse(const Duration(seconds: 1));
        expect(seen, hasLength(2));
        expect(seen.last.right.link, TripLink.lost);
      });
    });

    test('keeps the last known position, estimate and time', () {
      watching((time, feed, seen, _) {
        feed.report(reportAt(0.4, sequence: 0));
        time.elapse(const Duration(seconds: 5));

        final [live, lost] = seen;
        expect(lost.right, live.right.withLink(TripLink.lost));
      });
    });

    test('a disconnected phone knows at once', () {
      watching((time, feed, seen, _) {
        feed
          ..report(reportAt(0.4, sequence: 0))
          ..setConnected(false);
        time.flushMicrotasks();

        expect(seen.last.right.link, TripLink.lost);
      });
    });

    test('is reported once, not on every check', () {
      watching((time, feed, seen, _) {
        feed.report(reportAt(0.4, sequence: 0));
        time.elapse(const Duration(seconds: 20));

        expect(seen, hasLength(2));
      });
    });

    test('nothing is lost before the first update', () {
      watching((time, feed, seen, _) {
        // The connection state always starts as false.
        feed.setConnected(false);
        time.elapse(const Duration(seconds: 9));

        expect(seen, isEmpty);
      });
    });

    test('a suspended app does not blame the captain', () {
      fakeAsync((time) {
        final feed = FakeTripRepository();
        final seen = <Either<Failure, TripSnapshotEntity>>[];
        var suspended = Duration.zero;
        final clock = time.getClock(DateTime(2026));
        final subscription = WatchTrip(
          feed,
          now: () => clock.now().add(suspended),
        )(cornerTrip).listen(seen.add);
        time.flushMicrotasks();
        feed.report(reportAt(0.4, sequence: 0));
        time.elapse(const Duration(seconds: 1));

        // Timers stand still while the phone keeps the app frozen.
        suspended = const Duration(minutes: 3);
        time.elapse(const Duration(seconds: 1));
        expect(seen, hasLength(1));

        time.elapse(const Duration(seconds: 5));
        expect(seen.last.right.link, TripLink.lost);
        subscription.cancel();
      });
    });
  });

  group('getting the link back', () {
    test('takes a newer update, not just a connection', () {
      watching((time, feed, seen, _) {
        feed
          ..report(reportAt(0.4, sequence: 4))
          ..setConnected(false)
          ..setConnected(true);
        time.flushMicrotasks();
        expect(seen.last.right.link, TripLink.lost);

        feed.report(reportAt(0.7, sequence: 12));
        time.flushMicrotasks();
        expect(seen.last.right.link, TripLink.live);
        expect(seen.last.right.progress.fraction, closeTo(0.7, 0.01));
      });
    });

    test('retries by itself, waiting longer each time', () {
      watching((time, feed, seen, _) {
        feed
          ..report(reportAt(0.4, sequence: 0))
          ..setConnected(false);
        time.flushMicrotasks();

        time.elapse(const Duration(milliseconds: 7500));
        expect(feed.reconnects, 0);
        time.elapse(const Duration(milliseconds: 1000));
        expect(feed.reconnects, 1);
        time.elapse(const Duration(seconds: 15));
        expect(feed.reconnects, 1);
        time.elapse(const Duration(seconds: 1));
        expect(feed.reconnects, 2);
        time.elapse(const Duration(seconds: 60));
        expect(feed.reconnects, 4);
      });
    });

    test('a live link is never reconnected', () {
      watching((time, feed, seen, _) {
        for (var second = 0; second < 30; second++) {
          feed.report(reportAt(second / 30, sequence: second));
          time.elapse(const Duration(seconds: 1));
        }

        expect(feed.reconnects, 0);
        expect(
          seen.map((result) => result.right.link),
          everyElement(TripLink.live),
        );
      });
    });
  });

  group('the end', () {
    test('the captain reports it, the distance does not', () {
      watching((time, feed, seen, isDone) {
        feed.report(reportAt(1, sequence: 0));
        time.flushMicrotasks();
        expect(seen.last.right.hasArrived, isFalse);
        expect(isDone(), isFalse);

        feed.report(reportAt(1, sequence: 1, status: TripStatus.arrived));
        time.flushMicrotasks();
        expect(seen.last.right.hasArrived, isTrue);
        expect(seen.last.right.progress.remainingMeters, 0);
        expect(isDone(), isTrue);
      });
    });

    test('a captain who never answers is a failure, not a lost link', () {
      watching((time, feed, seen, isDone) {
        time.elapse(const Duration(seconds: 10));

        expect(seen.single.left, const NoAnswerFailure());
        expect(isDone(), isTrue);
      });
    });

    test('a feed that refuses the trip fails at once', () {
      watching((time, feed, seen, isDone) {
        feed.updates.add(const Left(NetworkFailure()));
        time.flushMicrotasks();

        expect(seen.single.left, const NetworkFailure());
        expect(isDone(), isTrue);
      });
    });
  });
}
