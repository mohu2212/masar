part of 'ride_tracking_bloc.dart';

sealed class RideTrackingEvent extends Equatable {
  const RideTrackingEvent();

  @override
  List<Object?> get props => const [];
}

final class StartTripEvent extends RideTrackingEvent {
  const StartTripEvent(this.route);

  final RideRouteEntity route;

  @override
  List<Object?> get props => [route];
}

/// The rider does not want to wait for the next automatic attempt.
final class ReconnectEvent extends RideTrackingEvent {
  const ReconnectEvent();
}

/// Demo control: cuts the link when it is live, restores it when it is lost.
final class ToggleOutageEvent extends RideTrackingEvent {
  const ToggleOutageEvent();
}

/// Closes a trip that arrived or never started.
final class LeaveTripEvent extends RideTrackingEvent {
  const LeaveTripEvent();
}
