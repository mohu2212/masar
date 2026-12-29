import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/errors/failures.dart';
import 'package:masar/core/usecases/base_usecase.dart';
import 'package:masar/modules/ride_module/data/datasources/local_trip_data_source.dart';
import 'package:masar/modules/ride_module/data/repository/captain_repository_impl.dart';
import 'package:masar/modules/ride_module/data/repository/trip_repository_impl.dart';
import 'package:masar/modules/ride_module/data/simulation/captain_simulator.dart';
import 'package:masar/modules/ride_module/data/simulation/demo_captain.dart';
import 'package:masar/modules/ride_module/data/simulation/simulated_drive.dart';
import 'package:masar/modules/ride_module/domain/entities/captain_update_entity.dart';
import 'package:masar/modules/ride_module/domain/entities/trip_entity.dart';
import 'package:masar/modules/ride_module/domain/entities/trip_snapshot_entity.dart';
import 'package:masar/modules/ride_module/domain/usecases/end_trip.dart';
import 'package:masar/modules/ride_module/domain/usecases/reconnect_trip.dart';
import 'package:masar/modules/ride_module/domain/usecases/simulate_outage.dart';
import 'package:masar/modules/ride_module/domain/usecases/start_trip.dart';
import 'package:masar/modules/ride_module/domain/usecases/watch_trip.dart';

import '../../../../helpers/ride_fixtures.dart';

/// The local feed, the simulated captain and the use cases together: a whole
/// trip without a network and without waiting for it.
void main() {
  late List<Either<Failure, TripSnapshotEntity>> seen;
  late TripEntity trip;

  void driving(
    void Function(
      FakeAsync time,
      TripRepositoryImpl trips,
      CaptainRepositoryImpl captain,
    )
    body,
  ) {
    fakeAsync((time) {
      final now = time.getClock(DateTime(2026, 12, 28, 16, 20)).now;
      final feed = LocalTripDataSource();
      final trips = TripRepositoryImpl(feed, now: now);
      final captain = CaptainRepositoryImpl(
        feed: feed,
        simulator: CaptainSimulator(now: now),
      );
      StreamSubscription<void>? watching;
      seen = [];
      StartTrip(trips: trips, captain: captain)(cornerRoute).then((result) {
        trip = result.right;
        watching = WatchTrip(trips, now: now)(trip).listen(seen.add);
      });
      time.flushMicrotasks();

      body(time, trips, captain);

      watching?.cancel();
      EndTrip(trips: trips, captain: captain)(trip);
      time
        ..flushMicrotasks()
        ..elapse(const Duration(seconds: 2));
      expect(time.pendingTimers, isEmpty, reason: 'the captain kept driving');
    });
  }

  TripSnapshotEntity last() => seen.last.right;

  test('a ten-minute trip arrives in a little over a minute', () {
    driving((time, trips, captain) {
      expect(last().progress.minutesLeft, 10);

      time.elapse(const Duration(seconds: 75));
      expect(last().progress.fraction, closeTo(1, 0.02));
      expect(last().hasArrived, isFalse);

      time.elapse(const Duration(seconds: 3));
      expect(last().hasArrived, isTrue);
      expect(
        seen.map((result) => result.right.link),
        everyElement(TripLink.live),
      );
    });
  });

  test('the car only moves forward', () {
    driving((time, trips, captain) {
      time.elapse(const Duration(seconds: 80));

      final distances = [for (final result in seen) result.right.distanceAlong];
      expect(distances, orderedEquals([...distances]..sort()));
    });
  });

  test('the captain keeps driving while the rider is offline', () {
    driving((time, trips, captain) {
      time.elapse(const Duration(seconds: 20));
      SimulateOutage(trips)(const NoParameters());
      time.elapse(const Duration(seconds: 6));

      expect(last().link, TripLink.lost);
      final whenLost = last().progress.fraction;

      ReconnectTrip(trips)(const NoParameters());
      time.elapse(const Duration(seconds: 1));

      expect(last().link, TripLink.live);
      expect(last().progress.fraction - whenLost, greaterThan(6 / 75 - 0.02));
    });
  });

  test('the link comes back by itself about eight seconds later', () {
    driving((time, trips, captain) {
      time.elapse(const Duration(seconds: 10));
      SimulateOutage(trips)(const NoParameters());
      time.elapse(const Duration(seconds: 7));
      expect(last().link, TripLink.lost);

      time.elapse(const Duration(seconds: 3));
      expect(last().link, TripLink.live);
    });
  });

  test('an arrival missed while offline is there on return', () {
    driving((time, trips, captain) {
      time.elapse(const Duration(seconds: 72));
      SimulateOutage(trips)(const NoParameters());
      time.elapse(const Duration(seconds: 6));
      expect(last().hasArrived, isFalse);

      time.elapse(const Duration(seconds: 4));
      expect(last().hasArrived, isTrue);
    });
  });

  group('the length of the simulation', () {
    SimulatedDrive drive(Duration duration) => SimulatedDrive(
      TripEntity(
        id: 'trip',
        sessionId: 'session',
        captain: demoCaptain,
        route: cornerRouteLasting(duration),
      ),
    );

    test('ten minutes play in 75 seconds', () {
      expect(
        drive(const Duration(minutes: 10)).playTime,
        const Duration(seconds: 75),
      );
    });

    test('a short hop is still visible, a long ride does not drag on', () {
      expect(
        drive(const Duration(minutes: 1)).playTime,
        const Duration(seconds: 20),
      );
      expect(
        drive(const Duration(hours: 1)).playTime,
        const Duration(minutes: 2),
      );
    });
  });

  test('a report points where the car is going', () {
    final report = SimulatedDrive(cornerTrip).reportAt(
      const Duration(seconds: 20),
      sequence: 20,
      capturedAt: DateTime(2026),
    );

    expect(report.heading, closeTo(180, 1));
    expect(report.status, TripStatus.onTheWay);
  });
}
