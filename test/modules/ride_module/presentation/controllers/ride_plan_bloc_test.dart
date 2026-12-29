import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/errors/failures.dart';
import 'package:masar/core/geo/geo_point.dart';
import 'package:masar/core/utils/request_state.dart';
import 'package:masar/modules/ride_module/domain/usecases/describe_point.dart';
import 'package:masar/modules/ride_module/domain/usecases/get_ride_route.dart';
import 'package:masar/modules/ride_module/presentation/controllers/ride_plan/ride_plan_bloc.dart';

import '../../../../helpers/fake_place_repository.dart';
import '../../../../helpers/fake_route_repository.dart';
import '../../../../helpers/ride_fixtures.dart';
import '../../../../helpers/test_clock.dart';

void main() {
  late FakePlaceRepository places;
  late FakeRouteRepository routes;

  late TestClock time;
  late RidePlanBloc bloc;

  setUp(() {
    places = FakePlaceRepository();
    routes = FakeRouteRepository();
    time = TestClock();
    bloc = time.run(
      () => RidePlanBloc(
        describePoint: DescribePoint(places),
        getRideRoute: GetRideRoute(routes),
      ),
    );
  });

  tearDown(() => bloc.close());

  Future<void> choose(GeoPoint point) async {
    bloc
      ..add(const LiftPinEvent())
      ..add(DropPinEvent(point));
    await time.pass(const Duration(seconds: 1));
    bloc.add(const ConfirmPlaceEvent());
    await time.settle();
  }

  group('the pin', () {
    test('names the place once it has rested', () async {
      bloc.add(const DropPinEvent(kingdomTower));
      await time.pass(const Duration(milliseconds: 300));
      expect(bloc.state.placeState, RequestState.loading);
      expect(bloc.state.canConfirm, isFalse);
      expect(places.lookups, isEmpty);

      await time.pass(const Duration(milliseconds: 200));
      expect(bloc.state.place?.name, 'برج المملكة');
      expect(bloc.state.canConfirm, isTrue);
    });

    test('dragged several times, asks only for the last place', () async {
      for (var i = 0; i < 5; i++) {
        bloc.add(
          DropPinEvent(GeoPoint(latitude: 24.70 + i / 100, longitude: 46.7)),
        );
        await time.pass(const Duration(milliseconds: 200));
      }
      await time.pass(const Duration(seconds: 1));

      expect(places.lookups, [
        const GeoPoint(latitude: 24.74, longitude: 46.7),
      ]);
    });

    test('a slow answer for an older place is ignored', () async {
      places.delay = const Duration(seconds: 2);
      bloc.add(const DropPinEvent(kingdomTower));
      await time.pass(const Duration(seconds: 1));
      bloc.add(const LiftPinEvent());
      await time.pass(const Duration(seconds: 3));

      expect(bloc.state.placeState, RequestState.loading);
      expect(bloc.state.place, isNull);
    });

    test('put back on the same spot, costs no request', () async {
      bloc.add(const DropPinEvent(kingdomTower));
      await time.pass(const Duration(seconds: 1));
      bloc
        ..add(const LiftPinEvent())
        ..add(const DropPinEvent(kingdomTower));
      await time.settle();

      expect(bloc.state.canConfirm, isTrue);
      expect(places.lookups, hasLength(1));
    });
  });

  group('confirming', () {
    test('goes from the pickup to the destination to the route', () async {
      await choose(kingdomTower);
      expect(bloc.state.step, RidePlanStep.destination);
      expect(bloc.state.pickup?.name, 'برج المملكة');
      expect(bloc.state.place, isNull);

      await choose(nationalMuseum);
      expect(bloc.state.step, RidePlanStep.preview);
      expect(bloc.state.destination?.name, 'المتحف الوطني');
      expect(bloc.state.routeState, RequestState.success);
      expect(bloc.state.route, cornerRoute);
    });

    test('a second tap does not skip a step', () async {
      await choose(kingdomTower);
      bloc.add(const ConfirmPlaceEvent());
      await time.settle();

      expect(bloc.state.step, RidePlanStep.destination);
    });

    test('a destination on top of the pickup is refused', () async {
      await choose(kingdomTower);
      await choose(const GeoPoint(latitude: 24.7120, longitude: 46.6744));

      expect(bloc.state.isDestinationTooClose, isTrue);
      expect(bloc.state.step, RidePlanStep.destination);
      expect(routes.requests, 0);
    });
  });

  group('the route', () {
    test('a failure can be retried', () async {
      routes.result = const Left(NetworkFailure());
      await choose(kingdomTower);
      await choose(nationalMuseum);
      expect(bloc.state.routeState, RequestState.error);
      expect(bloc.state.routeFailure, const NetworkFailure());

      routes
        ..result = Right(cornerRoute)
        ..delay = const Duration(seconds: 1);
      bloc.add(const RetryRouteEvent());
      await time.settle();
      expect(bloc.state.routeState, RequestState.loading);

      await time.pass(const Duration(seconds: 1));
      expect(bloc.state.routeState, RequestState.success);
    });

    test('an answer that comes after going back is ignored', () async {
      routes.delay = const Duration(seconds: 2);
      await choose(kingdomTower);
      await choose(nationalMuseum);
      bloc.add(const StepBackEvent());
      await time.pass(const Duration(seconds: 3));

      expect(bloc.state.step, RidePlanStep.destination);
      expect(bloc.state.route, isNull);
    });
  });

  group('going back', () {
    test('finds the previous choice ready to confirm', () async {
      await choose(kingdomTower);
      await choose(nationalMuseum);

      bloc.add(const StepBackEvent());
      await time.settle();
      expect(bloc.state.step, RidePlanStep.destination);
      expect(bloc.state.place?.name, 'المتحف الوطني');
      expect(bloc.state.canConfirm, isTrue);

      bloc.add(const StepBackEvent());
      await time.settle();
      expect(bloc.state.step, RidePlanStep.pickup);
      expect(bloc.state.place?.name, 'برج المملكة');
    });

    test('a reset forgets everything', () async {
      await choose(kingdomTower);
      await choose(nationalMuseum);
      bloc.add(const ResetPlanEvent());
      await time.settle();

      expect(bloc.state, const RidePlanState());
    });
  });
}
