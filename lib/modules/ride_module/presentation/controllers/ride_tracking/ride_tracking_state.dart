part of 'ride_tracking_bloc.dart';

final class RideTrackingState extends Equatable {
  const RideTrackingState({
    this.startState = RequestState.nothing,
    this.startFailure,
    this.trip,
    this.snapshot,
    this.reconnectState = RequestState.nothing,
  });

  /// Success for as long as the trip is on the screen.
  final RequestState startState;

  /// Read only while [startState] is an error.
  final Failure? startFailure;

  final TripEntity? trip;

  /// Null until the captain's first update.
  final TripSnapshotEntity? snapshot;

  final RequestState reconnectState;

  bool get isLost => snapshot?.link == TripLink.lost;
  bool get hasArrived => snapshot?.hasArrived ?? false;
  bool get isUnderWay => startState == RequestState.success && !hasArrived;

  RideTrackingState copyWith({
    TripSnapshotEntity? snapshot,
    RequestState? reconnectState,
  }) {
    return RideTrackingState(
      startState: startState,
      startFailure: startFailure,
      trip: trip,
      snapshot: snapshot ?? this.snapshot,
      reconnectState: reconnectState ?? this.reconnectState,
    );
  }

  @override
  List<Object?> get props => [
    startState,
    startFailure,
    trip,
    snapshot,
    reconnectState,
  ];
}
