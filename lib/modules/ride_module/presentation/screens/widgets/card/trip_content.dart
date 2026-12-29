import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/constants/app_translation_keys.dart';
import '../../../../../../core/utils/request_state.dart';
import '../../../../../../core/widgets/primary_button.dart';
import '../../../../domain/entities/trip_entity.dart';
import '../../../../domain/entities/trip_progress_entity.dart';
import '../../../controllers/ride_plan/ride_plan_bloc.dart';
import '../../../controllers/ride_tracking/ride_tracking_bloc.dart';
import 'captain_row.dart';
import 'card_heading.dart';
import 'ticket.dart';
import 'trip_ends.dart';
import 'trip_metrics.dart';
import 'trip_road.dart';
import 'trip_scene.dart';

/// The trip under way, with or without a link to the captain.
class TripContent extends StatelessWidget {
  const TripContent({
    required this.plan,
    required this.trip,
    required this.isLost,
    super.key,
  });

  final RidePlanState plan;
  final TripEntity trip;
  final bool isLost;

  @override
  Widget build(BuildContext context) {
    return Ticket(
      isLost: isLost,
      heading: CardHeading(
        title: context.tr(
          isLost
              ? AppTranslationKeys.lostTitle
              : AppTranslationKeys.trackingTitle,
        ),
        helper: isLost ? context.tr(AppTranslationKeys.lostHelper) : null,
      ),
      numbers: _TripProgress(
        trip: trip,
        builder: (context, progress) => TripMetrics(
          progress: progress,
          timeLabel: context.tr(
            isLost
                ? AppTranslationKeys.lostEta
                : AppTranslationKeys.trackingEta,
          ),
          distanceLabel: context.tr(
            isLost
                ? AppTranslationKeys.lostRemaining
                : AppTranslationKeys.trackingRemaining,
          ),
        ),
      ),
      scene: _TripProgress(
        trip: trip,
        builder: (context, progress) => Semantics(
          label: context.tr(
            AppTranslationKeys.progressLabel,
            namedArgs: {'percent': '${(progress.fraction * 100).round()}'},
          ),
          child: TripScene(
            road: isLost ? TripRoad.lost : TripRoad.live,
            position: progress.fraction,
          ),
        ),
      ),
      ends: TripEnds.trip(pickup: plan.pickup, destination: plan.destination),
      stub: isLost ? const _ReconnectButton() : CaptainRow(trip.captain),
    );
  }
}

/// The parts of the card that follow every update. The rest does not.
class _TripProgress extends StatelessWidget {
  const _TripProgress({required this.trip, required this.builder});

  final TripEntity trip;
  final BlocWidgetBuilder<TripProgressEntity> builder;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      RideTrackingBloc,
      RideTrackingState,
      TripProgressEntity
    >(
      // Until the first update, the whole trip is still ahead.
      selector: (state) => state.snapshot?.progress ?? trip.route.progressAt(0),
      builder: builder,
    );
  }
}

/// For the rider who does not want to wait for the next automatic attempt.
class _ReconnectButton extends StatelessWidget {
  const _ReconnectButton();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<RideTrackingBloc, RideTrackingState, bool>(
      selector: (state) => state.reconnectState == RequestState.loading,
      builder: (context, isReconnecting) => PrimaryButton(
        label: context.tr(AppTranslationKeys.retry),
        isLoading: isReconnecting,
        onPressed: () =>
            context.read<RideTrackingBloc>().add(const ReconnectEvent()),
      ),
    );
  }
}
