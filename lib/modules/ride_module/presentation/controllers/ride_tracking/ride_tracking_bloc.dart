import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:either_dart/either.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/usecases/base_usecase.dart';
import '../../../../../core/utils/app_logger.dart';
import '../../../../../core/utils/request_state.dart';
import '../../../domain/entities/ride_route_entity.dart';
import '../../../domain/entities/trip_entity.dart';
import '../../../domain/entities/trip_snapshot_entity.dart';
import '../../../domain/usecases/end_trip.dart';
import '../../../domain/usecases/reconnect_trip.dart';
import '../../../domain/usecases/simulate_outage.dart';
import '../../../domain/usecases/start_trip.dart';
import '../../../domain/usecases/watch_trip.dart';

part 'ride_tracking_event.dart';
part 'ride_tracking_state.dart';

/// The running trip, from the start to the arrival.
///
/// It changes about once a second. The car's position between two updates is
/// drawing, not state, and never passes through here.
class RideTrackingBloc extends Bloc<RideTrackingEvent, RideTrackingState> {
  RideTrackingBloc({
    required this._startTrip,
    required this._watchTrip,
    required this._reconnectTrip,
    required this._simulateOutage,
    required this._endTrip,
  }) : super(const RideTrackingState()) {
    // Runs for the whole trip, so a second tap on "start" is dropped.
    on<StartTripEvent>(_onStartTrip, transformer: droppable());
    on<ReconnectEvent>((_, emit) => _reconnect(emit), transformer: droppable());
    on<ToggleOutageEvent>(_onToggleOutage, transformer: droppable());
    on<LeaveTripEvent>(_onLeaveTrip, transformer: droppable());
  }

  final StartTrip _startTrip;
  final WatchTrip _watchTrip;
  final ReconnectTrip _reconnectTrip;
  final SimulateOutage _simulateOutage;
  final EndTrip _endTrip;

  Future<void> _onStartTrip(
    StartTripEvent event,
    Emitter<RideTrackingState> emit,
  ) async {
    emit(const RideTrackingState(startState: RequestState.loading));
    final started = await _startTrip(event.route);
    switch (started) {
      case Left(value: final failure):
        emit(_failed(failure));
      case Right(value: final trip):
        await _follow(trip, emit);
    }
  }

  Future<void> _follow(TripEntity trip, Emitter<RideTrackingState> emit) async {
    emit(RideTrackingState(startState: RequestState.success, trip: trip));
    await emit.forEach(
      _watchTrip(trip),
      onData: (result) => result.fold(_failed, _updated),
    );
    // A trip that cannot be followed is closed, so a retry starts clean.
    if (state.startState == RequestState.error) unawaited(_close(trip));
  }

  RideTrackingState _failed(Failure failure) =>
      RideTrackingState(startState: RequestState.error, startFailure: failure);

  RideTrackingState _updated(TripSnapshotEntity snapshot) {
    return state.copyWith(
      snapshot: snapshot,
      reconnectState: snapshot.link == TripLink.live
          ? RequestState.nothing
          : null,
    );
  }

  /// Success here only means the phone is connected again. The trip is live
  /// when the next update arrives.
  Future<void> _reconnect(Emitter<RideTrackingState> emit) async {
    emit(state.copyWith(reconnectState: RequestState.loading));
    final result = await _reconnectTrip(const NoParameters());
    emit(
      state.copyWith(
        reconnectState: result.isRight
            ? RequestState.success
            : RequestState.error,
      ),
    );
  }

  Future<void> _onToggleOutage(
    ToggleOutageEvent event,
    Emitter<RideTrackingState> emit,
  ) async {
    if (state.isLost) return _reconnect(emit);
    final result = await _simulateOutage(const NoParameters());
    if (result case Left(value: final failure)) {
      AppLogger.warning('The demo outage did not start', error: failure);
    }
  }

  Future<void> _onLeaveTrip(
    LeaveTripEvent event,
    Emitter<RideTrackingState> emit,
  ) async {
    if (state.isUnderWay || state.startState == RequestState.loading) return;
    final trip = state.trip;
    emit(const RideTrackingState());
    if (trip != null) await _close(trip);
  }

  Future<void> _close(TripEntity trip) async {
    final result = await _endTrip(trip);
    if (result case Left(value: final failure)) {
      // The rider is done either way, and nothing on screen depends on it.
      AppLogger.warning('The trip was not removed', error: failure);
    }
  }
}
