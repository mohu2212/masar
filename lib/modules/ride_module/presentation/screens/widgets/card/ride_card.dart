import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/constants/app_translation_keys.dart';
import '../../../controllers/ride_plan/ride_plan_bloc.dart';
import '../../../controllers/ride_stage.dart';
import '../../../controllers/ride_tracking/ride_tracking_bloc.dart';
import 'arrival_content.dart';
import 'place_content.dart';
import 'plan_error_content.dart';
import 'ride_card_frame.dart';
import 'route_content.dart';
import 'trip_content.dart';
import 'trip_road.dart';
import 'trip_scene.dart';

/// The one card of the screen, with the content of the current stage.
///
/// Contents are given the state they draw and do not watch the BLoCs, so a
/// content that is fading out keeps showing what it showed.
class RideCard extends StatelessWidget {
  const RideCard({required this.onHeightChanged, super.key});

  final ValueChanged<double> onHeightChanged;

  @override
  Widget build(BuildContext context) {
    final plan = context.watch<RidePlanBloc>().state;
    return BlocBuilder<RideTrackingBloc, RideTrackingState>(
      // Updates from the captain change the numbers only, and those rebuild on
      // their own.
      buildWhen: (before, after) =>
          RideStage.of(plan, before) != RideStage.of(plan, after),
      builder: (context, tracking) {
        final stage = RideStage.of(plan, tracking);
        return RideCardFrame(
          contentKey: ValueKey(_CardGroup.of(stage)),
          onHeightChanged: onHeightChanged,
          child: _StageContent(stage: stage, plan: plan, tracking: tracking),
        );
      },
    );
  }
}

/// Stages that look alike. Inside a group the text changes in place; between
/// groups the card fades.
enum _CardGroup {
  place,
  route,
  trip,
  arrival;

  factory _CardGroup.of(RideStage stage) => switch (stage) {
    RideStage.pickup || RideStage.destination => place,
    RideStage.routeLoading ||
    RideStage.routeError ||
    RideStage.preview ||
    RideStage.starting ||
    RideStage.startError => route,
    RideStage.tracking || RideStage.lost => trip,
    RideStage.arrived => arrival,
  };
}

class _StageContent extends StatelessWidget {
  const _StageContent({
    required this.stage,
    required this.plan,
    required this.tracking,
  });

  final RideStage stage;
  final RidePlanState plan;
  final RideTrackingState tracking;

  @override
  Widget build(BuildContext context) {
    final trip = tracking.trip;
    return switch (stage) {
      RideStage.pickup || RideStage.destination => PlaceContent(plan: plan),
      RideStage.routeLoading ||
      RideStage.preview ||
      RideStage.starting => RouteContent(
        plan: plan,
        route: stage == RideStage.routeLoading ? null : plan.route,
        isStarting: stage == RideStage.starting,
        onStart: () => _start(context),
      ),
      RideStage.routeError => PlanErrorContent(
        plan: plan,
        title: context.tr(AppTranslationKeys.routeErrorTitle),
        scene: const TripScene(road: TripRoad.broken),
        failure: plan.routeFailure,
        onRetry: () =>
            context.read<RidePlanBloc>().add(const RetryRouteEvent()),
      ),
      RideStage.startError => PlanErrorContent(
        plan: plan,
        title: context.tr(AppTranslationKeys.startErrorTitle),
        scene: const TripScene(road: TripRoad.live, position: 0),
        failure: tracking.startFailure,
        onRetry: () => _start(context),
      ),
      RideStage.tracking || RideStage.lost =>
        trip == null
            ? const SizedBox.shrink()
            : TripContent(
                plan: plan,
                trip: trip,
                isLost: stage == RideStage.lost,
              ),
      RideStage.arrived => ArrivalContent(
        plan: plan,
        arrivedAt: tracking.snapshot?.receivedAt,
      ),
    };
  }

  void _start(BuildContext context) {
    final route = plan.route;
    if (route == null) return;
    context.read<RideTrackingBloc>().add(StartTripEvent(route));
  }
}
