import 'package:bloc_test/bloc_test.dart';
import 'package:either_dart/either.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/errors/failures.dart';
import 'package:masar/core/utils/request_state.dart';
import 'package:masar/modules/ride_module/domain/entities/captain_update_entity.dart';
import 'package:masar/modules/ride_module/domain/usecases/end_trip.dart';
import 'package:masar/modules/ride_module/domain/usecases/reconnect_trip.dart';
import 'package:masar/modules/ride_module/domain/usecases/simulate_outage.dart';
import 'package:masar/modules/ride_module/domain/usecases/start_trip.dart';
import 'package:masar/modules/ride_module/domain/usecases/watch_trip.dart';
import 'package:masar/modules/ride_module/presentation/controllers/ride_tracking/ride_tracking_bloc.dart';

import '../../../../helpers/fake_captain_repository.dart';
import '../../../../helpers/fake_trip_repository.dart';
import '../../../../helpers/ride_fixtures.dart';

void main() {
  late FakeTripRepository trips;
  late FakeCaptainRepository captain;

  RideTrackingBloc build() => RideTrackingBloc(
    startTrip: StartTrip(trips: trips, captain: captain),
    watchTrip: WatchTrip(trips),
    reconnectTrip: ReconnectTrip(trips),
    simulateOutage: SimulateOutage(trips),
    endTrip: EndTrip(trips: trips, captain: captain),
  );

  setUp(() {
    trips = FakeTripRepository();
    captain = FakeCaptainRepository();
  });

  Future<void> start(RideTrackingBloc bloc) async {
    bloc.add(StartTripEvent(cornerRoute));
    await pumpEventQueue();
  }

  blocTest<RideTrackingBloc, RideTrackingState>(
    'a trip starts and follows the captain',
    build: build,
    act: (bloc) async {
      await start(bloc);
      trips.report(reportAt(0.5, sequence: 0));
    },
    expect: () => [
      const RideTrackingState(startState: RequestState.loading),
      RideTrackingState(startState: RequestState.success, trip: cornerTrip),
      isA<RideTrackingState>()
          .having((state) => state.snapshot?.progress.minutesLeft, 'minutes', 5)
          .having((state) => state.isLost, 'isLost', isFalse),
    ],
  );

  blocTest<RideTrackingBloc, RideTrackingState>(
    'two taps on start make one trip',
    build: build,
    act: (bloc) async {
      bloc
        ..add(StartTripEvent(cornerRoute))
        ..add(StartTripEvent(cornerRoute));
      await pumpEventQueue();
    },
    verify: (_) => expect(captain.drives, 1),
  );

  group('a trip that does not start', () {
    blocTest<RideTrackingBloc, RideTrackingState>(
      'keeps the failure, and a retry works',
      setUp: () => trips.startResult = const Left(NetworkFailure()),
      build: build,
      act: (bloc) async {
        await start(bloc);
        trips.startResult = const Right(null);
        await start(bloc);
      },
      expect: () => [
        const RideTrackingState(startState: RequestState.loading),
        const RideTrackingState(
          startState: RequestState.error,
          startFailure: NetworkFailure(),
        ),
        const RideTrackingState(startState: RequestState.loading),
        RideTrackingState(startState: RequestState.success, trip: cornerTrip),
      ],
    );

    blocTest<RideTrackingBloc, RideTrackingState>(
      'does not leave an open trip behind',
      setUp: () => captain.driveResult = const Left(NetworkFailure()),
      build: build,
      act: start,
      verify: (bloc) {
        expect(bloc.state.startState, RequestState.error);
        expect(trips.endedTrips, [cornerTrip.id]);
      },
    );

    test('a silent captain ends it after ten seconds', () {
      fakeAsync((time) {
        final clock = time.getClock(DateTime(2026));
        final bloc = RideTrackingBloc(
          startTrip: StartTrip(trips: trips, captain: captain),
          watchTrip: WatchTrip(trips, now: clock.now),
          reconnectTrip: ReconnectTrip(trips),
          simulateOutage: SimulateOutage(trips),
          endTrip: EndTrip(trips: trips, captain: captain),
        )..add(StartTripEvent(cornerRoute));
        time.elapse(const Duration(seconds: 11));

        expect(bloc.state.startFailure, const NoAnswerFailure());
        expect(captain.stops, 1);
        expect(trips.endedTrips, [cornerTrip.id]);
        bloc.close();
      });
    });
  });

  group('a lost link', () {
    Future<void> lose(RideTrackingBloc bloc) async {
      await start(bloc);
      trips
        ..report(reportAt(0.5, sequence: 0))
        ..setConnected(false);
      await pumpEventQueue();
    }

    blocTest<RideTrackingBloc, RideTrackingState>(
      'the button reconnects at once',
      build: build,
      act: (bloc) async {
        await lose(bloc);
        bloc.add(const ReconnectEvent());
        await pumpEventQueue();
      },
      skip: 4,
      expect: () => [
        isA<RideTrackingState>().having(
          (state) => state.reconnectState,
          'reconnect',
          RequestState.loading,
        ),
        isA<RideTrackingState>()
            .having(
              (state) => state.reconnectState,
              'reconnect',
              RequestState.success,
            )
            .having((state) => state.isLost, 'still lost', isTrue),
      ],
      verify: (_) => expect(trips.reconnects, 1),
    );

    blocTest<RideTrackingBloc, RideTrackingState>(
      'a failed attempt leaves the button usable',
      setUp: () => trips.reconnectResult = const Left(NetworkFailure()),
      build: build,
      act: (bloc) async {
        await lose(bloc);
        bloc.add(const ReconnectEvent());
        await pumpEventQueue();
        bloc.add(const ReconnectEvent());
        await pumpEventQueue();
      },
      verify: (bloc) {
        expect(trips.reconnects, 2);
        expect(bloc.state.reconnectState, RequestState.error);
      },
    );

    blocTest<RideTrackingBloc, RideTrackingState>(
      'the next update brings the trip back',
      build: build,
      act: (bloc) async {
        await lose(bloc);
        bloc.add(const ReconnectEvent());
        await pumpEventQueue();
        trips.report(reportAt(0.7, sequence: 8));
        await pumpEventQueue();
      },
      verify: (bloc) {
        expect(bloc.state.isLost, isFalse);
        expect(bloc.state.reconnectState, RequestState.nothing);
      },
    );

    blocTest<RideTrackingBloc, RideTrackingState>(
      'the demo button cuts a live link and restores a lost one',
      build: build,
      act: (bloc) async {
        await start(bloc);
        trips.report(reportAt(0.5, sequence: 0));
        await pumpEventQueue();
        bloc.add(const ToggleOutageEvent());
        await pumpEventQueue();
        expect((trips.outages, trips.reconnects), (1, 0));

        trips.setConnected(false);
        await pumpEventQueue();
        bloc.add(const ToggleOutageEvent());
        await pumpEventQueue();
        expect((trips.outages, trips.reconnects), (1, 1));
      },
    );
  });

  group('leaving', () {
    blocTest<RideTrackingBloc, RideTrackingState>(
      'after the arrival closes the trip and starts over',
      build: build,
      act: (bloc) async {
        await start(bloc);
        trips.report(reportAt(1, sequence: 0, status: TripStatus.arrived));
        await pumpEventQueue();
        expect(bloc.state.hasArrived, isTrue);

        bloc.add(const LeaveTripEvent());
        await pumpEventQueue();
        expect(bloc.state, const RideTrackingState());
        expect(trips.endedTrips, [cornerTrip.id]);

        await start(bloc);
        expect(bloc.state.isUnderWay, isTrue);
      },
    );

    blocTest<RideTrackingBloc, RideTrackingState>(
      'is not possible on the way',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc.add(const LeaveTripEvent());
        await pumpEventQueue();
      },
      verify: (bloc) {
        expect(bloc.state.isUnderWay, isTrue);
        expect(trips.endedTrips, isEmpty);
      },
    );
  });
}
