import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/constants/app_translation_keys.dart';
import '../../../../../../core/errors/failures.dart';
import '../../../../../../core/extensions/failure_extensions.dart';
import '../../../../../../core/widgets/primary_button.dart';
import '../../../controllers/ride_plan/ride_plan_bloc.dart';
import 'card_heading.dart';
import 'ticket.dart';
import 'trip_ends.dart';
import 'trip_scene.dart';

/// The route did not load, or the trip did not open.
class PlanErrorContent extends StatelessWidget {
  const PlanErrorContent({
    required this.plan,
    required this.title,
    required this.scene,
    required this.failure,
    required this.onRetry,
    super.key,
  });

  final RidePlanState plan;
  final String title;

  /// The road is broken only when it is the road that failed.
  final TripScene scene;
  final Failure? failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Ticket(
      heading: CardHeading(title: title, helper: failure?.localize(context)),
      scene: scene,
      ends: TripEnds.trip(pickup: plan.pickup, destination: plan.destination),
      stub: PrimaryButton(
        label: context.tr(AppTranslationKeys.retry),
        onPressed: onRetry,
      ),
    );
  }
}
