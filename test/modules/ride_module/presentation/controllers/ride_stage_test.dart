import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/utils/request_state.dart';
import 'package:masar/modules/ride_module/domain/entities/trip_snapshot_entity.dart';
import 'package:masar/modules/ride_module/presentation/controllers/ride_plan/ride_plan_bloc.dart';
import 'package:masar/modules/ride_module/presentation/controllers/ride_stage.dart';
import 'package:masar/modules/ride_module/presentation/controllers/ride_tracking/ride_tracking_bloc.dart';

import '../../../../helpers/ride_fixtures.dart';

void main() {
  const noTrip = RideTrackingState();
  const preview = RidePlanState(
    step: RidePlanStep.preview,
    routeState: RequestState.success,
  );

  RideTrackingState trip({TripLink? link, bool hasArrived = false}) {
    return RideTrackingState(
      startState: RequestState.success,
      trip: cornerTrip,
      snapshot: link == null
          ? null
          : TripSnapshotEntity(
              distanceAlong: 0,
              progress: cornerRoute.progressAt(0),
              receivedAt: DateTime(2026),
              hasArrived: hasArrived,
              link: link,
            ),
    );
  }

  test('before the trip, the plan decides', () {
    const plans = [
      (RidePlanState(), RideStage.pickup),
      (RidePlanState(step: RidePlanStep.destination), RideStage.destination),
      (RidePlanState(step: RidePlanStep.preview), RideStage.routeLoading),
      (
        RidePlanState(
          step: RidePlanStep.preview,
          routeState: RequestState.loading,
        ),
        RideStage.routeLoading,
      ),
      (
        RidePlanState(
          step: RidePlanStep.preview,
          routeState: RequestState.error,
        ),
        RideStage.routeError,
      ),
      (preview, RideStage.preview),
    ];

    for (final (plan, stage) in plans) {
      expect(RideStage.of(plan, noTrip), stage);
    }
  });

  test('from the start on, the trip decides', () {
    final trips = [
      (
        const RideTrackingState(startState: RequestState.loading),
        RideStage.starting,
      ),
      (
        const RideTrackingState(startState: RequestState.error),
        RideStage.startError,
      ),
      // The trip is open and the captain has not reported yet.
      (trip(), RideStage.tracking),
      (trip(link: TripLink.live), RideStage.tracking),
      (trip(link: TripLink.lost), RideStage.lost),
      (trip(link: TripLink.live, hasArrived: true), RideStage.arrived),
    ];

    for (final (tracking, stage) in trips) {
      expect(RideStage.of(preview, tracking), stage);
    }
  });

  test('there is no way back once the trip is starting', () {
    expect(RideStage.values.where((stage) => stage.canStepBack), [
      RideStage.destination,
      RideStage.routeLoading,
      RideStage.routeError,
      RideStage.preview,
      RideStage.startError,
    ]);
  });
}
