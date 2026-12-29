import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/request_state.dart';
import 'ride_plan/ride_plan_bloc.dart';
import 'ride_tracking/ride_tracking_bloc.dart';

/// What the rider is looking at.
///
/// Worked out in one place from the two BLoCs, so the card, the map and the
/// buttons can never disagree about it.
enum RideStage {
  pickup,
  destination,
  routeLoading,
  routeError,
  preview,

  /// The trip is being opened. The preview stays, with a busy button.
  starting,
  startError,
  tracking,
  lost,
  arrived;

  factory RideStage.of(RidePlanState plan, RideTrackingState tracking) {
    if (tracking.hasArrived) return arrived;
    return switch (tracking.startState) {
      RequestState.loading => starting,
      RequestState.error => startError,
      RequestState.success => tracking.isLost ? lost : RideStage.tracking,
      RequestState.nothing => switch (plan.step) {
        RidePlanStep.pickup => pickup,
        RidePlanStep.destination => destination,
        RidePlanStep.preview => switch (plan.routeState) {
          RequestState.nothing || RequestState.loading => routeLoading,
          RequestState.error => routeError,
          RequestState.success => preview,
        },
      },
    };
  }

  /// The map moves under a fixed pin.
  bool get isChoosing => this == pickup || this == destination;

  /// The car is on the road.
  bool get isUnderWay => this == tracking || this == lost;

  bool get canStepBack => switch (this) {
    destination || routeLoading || routeError || preview || startError => true,
    pickup || starting || tracking || lost || arrived => false,
  };
}

extension RideStageContext on BuildContext {
  /// Rebuilds the caller when the stage changes, and only then.
  RideStage watchRideStage() {
    final (plan, tracking) = (read<RidePlanBloc>(), read<RideTrackingBloc>());
    RideStage current() => RideStage.of(plan.state, tracking.state);
    // Either BLoC can move the ride to another stage.
    select((RidePlanBloc _) => current());
    return select((RideTrackingBloc _) => current());
  }
}
