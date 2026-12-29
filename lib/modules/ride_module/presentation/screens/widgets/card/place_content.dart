import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/constants/app_translation_keys.dart';
import '../../../../../../core/widgets/primary_button.dart';
import '../../../controllers/ride_plan/ride_plan_bloc.dart';
import 'card_heading.dart';
import 'ticket.dart';
import 'trip_ends.dart';
import 'trip_road.dart';
import 'trip_scene.dart';

/// Choosing the pickup, then the destination.
class PlaceContent extends StatelessWidget {
  const PlaceContent({required this.plan, super.key});

  final RidePlanState plan;

  @override
  Widget build(BuildContext context) {
    final isPickup = plan.step == RidePlanStep.pickup;
    final place = plan.isPlaceKnown ? plan.place : null;
    return Ticket(
      heading: CardHeading(
        title: context.tr(
          isPickup
              ? AppTranslationKeys.pickupTitle
              : AppTranslationKeys.destinationTitle,
        ),
        helper: context.tr(_helperKey),
        isError: plan.isDestinationTooClose,
      ),
      scene: TripScene(road: isPickup ? TripRoad.open : TripRoad.planned),
      ends: isPickup
          ? TripEnds.pickup(pickup: place)
          : TripEnds.trip(pickup: plan.pickup, destination: place),
      stub: PrimaryButton(
        label: context.tr(
          isPickup
              ? AppTranslationKeys.pickupAction
              : AppTranslationKeys.destinationAction,
        ),
        onPressed: plan.canConfirm
            ? () => context.read<RidePlanBloc>().add(const ConfirmPlaceEvent())
            : null,
      ),
    );
  }

  String get _helperKey {
    if (plan.step == RidePlanStep.pickup) {
      return AppTranslationKeys.pickupHelper;
    }
    return plan.isDestinationTooClose
        ? AppTranslationKeys.destinationTooClose
        : AppTranslationKeys.destinationHelper;
  }
}
