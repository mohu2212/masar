import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/constants/app_translation_keys.dart';
import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/widgets/primary_button.dart';
import '../../../../domain/entities/ride_route_entity.dart';
import '../../../controllers/ride_plan/ride_plan_bloc.dart';
import 'card_heading.dart';
import 'ticket.dart';
import 'trip_ends.dart';
import 'trip_metrics.dart';
import 'trip_metrics_placeholder.dart';
import 'trip_road.dart';
import 'trip_scene.dart';

/// The way between the two places: first looked for, then ready to drive.
///
/// One content for both, and as high in both. The numbers and the road fill in
/// when the route arrives, and nothing moves.
class RouteContent extends StatelessWidget {
  const RouteContent({
    required this.plan,
    required this.route,
    required this.isStarting,
    required this.onStart,
    super.key,
  });

  final RidePlanState plan;

  /// Null until the routing server answers, which takes ten seconds at most.
  final RideRouteEntity? route;
  final bool isStarting;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final route = this.route;
    final isReady = route != null;
    return Ticket(
      heading: CardHeading(
        title: context.tr(
          isReady
              ? AppTranslationKeys.routeReadyTitle
              : AppTranslationKeys.routeLoadingTitle,
        ),
      ),
      numbers: _Fade(
        child: isReady ? _RouteNumbers(route) : const TripMetricsPlaceholder(),
      ),
      scene: TripScene(
        road: isReady ? TripRoad.live : TripRoad.searching,
        position: isReady ? 0 : null,
      ),
      ends: TripEnds.trip(pickup: plan.pickup, destination: plan.destination),
      stub: _Fade(
        child: isReady
            ? PrimaryButton(
                label: context.tr(AppTranslationKeys.startAction),
                isLoading: isStarting,
                onPressed: onStart,
              )
            : const _WaitingNote(),
      ),
    );
  }
}

class _RouteNumbers extends StatelessWidget {
  const _RouteNumbers(this.route);

  final RideRouteEntity route;

  @override
  Widget build(BuildContext context) {
    // The map data has no name for some roads.
    final street = route.mainStreet;
    return TripMetrics(
      progress: route.progressAt(0),
      timeLabel: street == null
          ? context.tr(AppTranslationKeys.routeDuration)
          : context.tr(
              AppTranslationKeys.routeVia,
              namedArgs: {'street': street},
            ),
      distanceLabel: context.tr(AppTranslationKeys.routeDistance),
    );
  }
}

/// In the place of the button, which has nothing to start yet.
class _WaitingNote extends StatelessWidget {
  const _WaitingNote();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: tokens.sizes.button),
      child: Center(
        heightFactor: 1,
        child: Text(
          context.tr(AppTranslationKeys.routeLoadingHelper),
          style: tokens.text.note,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _Fade extends StatelessWidget {
  const _Fade({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: context.motion(context.tokens.durations.cardSwitch),
      child: child,
    );
  }
}
