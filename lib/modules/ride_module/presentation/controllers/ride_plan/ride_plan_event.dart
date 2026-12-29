part of 'ride_plan_bloc.dart';

sealed class RidePlanEvent extends Equatable {
  const RidePlanEvent();

  @override
  List<Object?> get props => const [];
}

/// Anything the pin does. Handled together, so the newest movement always
/// cancels the lookup of an older one.
sealed class PinEvent extends RidePlanEvent {
  const PinEvent();
}

/// The map started moving under the pin.
final class LiftPinEvent extends PinEvent {
  const LiftPinEvent();
}

/// The map stopped, and the pin is on [point].
final class DropPinEvent extends PinEvent {
  const DropPinEvent(this.point);

  final GeoPoint point;

  @override
  List<Object?> get props => [point];
}

/// Anything that may ask for a route. Handled together, so there is one
/// request at a time and its answer is the newest.
sealed class RouteEvent extends RidePlanEvent {
  const RouteEvent();
}

/// Takes the place under the pin as the pickup or the destination.
final class ConfirmPlaceEvent extends RouteEvent {
  const ConfirmPlaceEvent();
}

final class RetryRouteEvent extends RouteEvent {
  const RetryRouteEvent();
}

final class StepBackEvent extends RidePlanEvent {
  const StepBackEvent();
}

final class ResetPlanEvent extends RidePlanEvent {
  const ResetPlanEvent();
}
