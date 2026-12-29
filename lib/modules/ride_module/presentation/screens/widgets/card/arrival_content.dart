import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/constants/app_assets.dart';
import '../../../../../../core/constants/app_translation_keys.dart';
import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/extensions/measure_extensions.dart';
import '../../../../../../core/widgets/app_icon.dart';
import '../../../../../../core/widgets/primary_button.dart';
import '../../../controllers/ride_plan/ride_plan_bloc.dart';
import '../../../controllers/ride_tracking/ride_tracking_bloc.dart';
import 'card_heading.dart';
import 'split_line.dart';
import 'ticket.dart';
import 'trip_ends.dart';
import 'trip_road.dart';
import 'trip_scene.dart';

/// The trip is over: the ticket is stamped and torn. Closing it brings back
/// the first step.
class ArrivalContent extends StatelessWidget {
  const ArrivalContent({
    required this.plan,
    required this.arrivedAt,
    super.key,
  });

  final RidePlanState plan;
  final DateTime? arrivedAt;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Ticket(
      isTorn: true,
      heading: Row(
        spacing: tokens.space.md,
        children: [
          Expanded(
            child: CardHeading(
              title: context.tr(AppTranslationKeys.arrivedTitle),
              helper: context.tr(AppTranslationKeys.arrivedHelper),
            ),
          ),
          const _Stamp(),
        ],
      ),
      scene: const TripScene(road: TripRoad.done, position: 1),
      ends: TripEnds.trip(pickup: plan.pickup, destination: plan.destination),
      stub: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.space.md,
        children: [
          _TripFacts(
            arrivedAt: arrivedAt,
            distanceMeters: plan.route?.distanceMeters,
          ),
          PrimaryButton(
            label: context.tr(AppTranslationKeys.arrivedAction),
            onPressed: () {
              context.read<RideTrackingBloc>().add(const LeaveTripEvent());
              context.read<RidePlanBloc>().add(const ResetPlanEvent());
            },
          ),
        ],
      ),
    );
  }
}

/// When the trip ended, and how long it was.
class _TripFacts extends StatelessWidget {
  const _TripFacts({required this.arrivedAt, required this.distanceMeters});

  final DateTime? arrivedAt;
  final double? distanceMeters;

  @override
  Widget build(BuildContext context) {
    final styles = context.tokens.text;
    final (arrivedAt, distanceMeters) = (this.arrivedAt, this.distanceMeters);
    return SplitLine(
      start: Text(
        arrivedAt == null
            ? ''
            : context.tr(
                AppTranslationKeys.arrivedAt,
                namedArgs: {'time': context.clockText(arrivedAt)},
              ),
        style: styles.fact,
      ),
      end: distanceMeters == null
          ? null
          : Text(context.distanceText(distanceMeters), style: styles.note),
    );
  }
}

/// Comes down on the ticket once the card is there.
class _Stamp extends StatelessWidget {
  const _Stamp();

  static const _curve = Interval(0.3, 0.75, curve: Curves.easeInCubic);

  /// How large it looks before it touches the ticket.
  static const _raisedScale = 1.7;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: context.motion(tokens.durations.ticketTear),
      curve: _curve,
      builder: (context, landed, stamp) => Opacity(
        opacity: landed,
        child: Transform.scale(
          scale: _raisedScale + (1 - _raisedScale) * landed,
          child: stamp,
        ),
      ),
      child: AppIcon(AppAssets.arrivedStamp, size: tokens.sizes.arrivedStamp),
    );
  }
}
