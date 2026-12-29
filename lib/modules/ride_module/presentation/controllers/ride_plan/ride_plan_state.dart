part of 'ride_plan_bloc.dart';

enum RidePlanStep { pickup, destination, preview }

final class RidePlanState extends Equatable {
  const RidePlanState({
    this.step = RidePlanStep.pickup,
    this.placeState = RequestState.nothing,
    this.place,
    this.pickup,
    this.destination,
    this.routeState = RequestState.nothing,
    this.route,
    this.routeFailure,
  });

  final RidePlanStep step;

  /// The place under the pin. While [placeState] is loading it is still the
  /// previous one.
  final PlaceEntity? place;
  final RequestState placeState;

  final PlaceEntity? pickup;
  final PlaceEntity? destination;

  final RequestState routeState;
  final RideRouteEntity? route;

  /// Read only while [routeState] is an error.
  final Failure? routeFailure;

  bool get isPlaceKnown => placeState == RequestState.success;

  /// About the last known place, so the note stays until the pin rests
  /// somewhere better. Hiding it at every movement would resize the card.
  bool get isDestinationTooClose {
    final (place, pickup) = (this.place, this.pickup);
    return step == RidePlanStep.destination &&
        place != null &&
        pickup != null &&
        place.isTooCloseTo(pickup);
  }

  bool get canConfirm =>
      step != RidePlanStep.preview && isPlaceKnown && !isDestinationTooClose;

  RidePlanState copyWith({
    RidePlanStep? step,
    RequestState? placeState,
    PlaceEntity? place,
    PlaceEntity? destination,
    RequestState? routeState,
    RideRouteEntity? route,
    Failure? routeFailure,
  }) {
    return RidePlanState(
      step: step ?? this.step,
      placeState: placeState ?? this.placeState,
      place: place ?? this.place,
      pickup: pickup,
      destination: destination ?? this.destination,
      routeState: routeState ?? this.routeState,
      route: route ?? this.route,
      routeFailure: routeFailure ?? this.routeFailure,
    );
  }

  @override
  List<Object?> get props => [
    step,
    placeState,
    place,
    pickup,
    destination,
    routeState,
    route,
    routeFailure,
  ];
}
