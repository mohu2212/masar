import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/geo/geo_math.dart';
import '../../../../../core/geo/geo_point.dart';
import '../../../../../core/utils/request_state.dart';
import '../../../domain/entities/place_entity.dart';
import '../../../domain/entities/ride_route_entity.dart';
import '../../../domain/usecases/describe_point.dart';
import '../../../domain/usecases/get_ride_route.dart';

part 'ride_plan_event.dart';
part 'ride_plan_state.dart';

/// Everything before the trip: the pickup, the destination and the route.
class RidePlanBloc extends Bloc<RidePlanEvent, RidePlanState> {
  RidePlanBloc({required this._describePoint, required this._getRideRoute})
    : super(const RidePlanState()) {
    on<PinEvent>(_onPin, transformer: restartable());
    on<RouteEvent>(
      (event, emit) => switch (event) {
        ConfirmPlaceEvent() => _confirmPlace(emit),
        RetryRouteEvent() => _loadRoute(emit),
      },
      transformer: restartable(),
    );
    on<StepBackEvent>(_onStepBack);
    on<ResetPlanEvent>((_, emit) => emit(const RidePlanState()));
  }

  final DescribePoint _describePoint;
  final GetRideRoute _getRideRoute;

  /// The pin has to rest this long before a lookup is worth a request.
  static const _settleTime = Duration(milliseconds: 400);

  /// Closer than this, the pin is back where it was.
  static const _samePointMeters = 2.0;

  Future<void> _onPin(PinEvent event, Emitter<RidePlanState> emit) async {
    final step = state.step;
    if (step == RidePlanStep.preview) return;

    switch (event) {
      case LiftPinEvent():
        emit(state.copyWith(placeState: RequestState.loading));

      case DropPinEvent(:final point):
        final known = state.place;
        if (known != null &&
            distanceBetween(known.point, point) < _samePointMeters) {
          emit(state.copyWith(placeState: RequestState.success));
          return;
        }
        emit(state.copyWith(placeState: RequestState.loading));
        await Future<void>.delayed(_settleTime);
        if (emit.isDone) return;
        final place = await _describePoint(point);
        // The answer belongs to the step that asked for it.
        if (state.step != step) return;
        emit(state.copyWith(placeState: RequestState.success, place: place));
    }
  }

  Future<void> _confirmPlace(Emitter<RidePlanState> emit) async {
    if (!state.canConfirm) return;
    if (state.step == RidePlanStep.pickup) {
      // The map now moves to the suggested destination, which drops the pin.
      emit(
        RidePlanState(
          step: RidePlanStep.destination,
          pickup: state.place,
          placeState: RequestState.loading,
        ),
      );
    } else {
      emit(
        state.copyWith(step: RidePlanStep.preview, destination: state.place),
      );
      await _loadRoute(emit);
    }
  }

  Future<void> _loadRoute(Emitter<RidePlanState> emit) async {
    final (pickup, destination) = (state.pickup, state.destination);
    if (pickup == null || destination == null) return;

    emit(state.copyWith(routeState: RequestState.loading));
    final result = await _getRideRoute(
      GetRideRouteParams(pickup: pickup, destination: destination),
    );
    // The rider may have gone back while the server was busy.
    if (state.step != RidePlanStep.preview ||
        state.destination != destination) {
      return;
    }
    emit(
      result.fold(
        (failure) => state.copyWith(
          routeState: RequestState.error,
          routeFailure: failure,
        ),
        (route) =>
            state.copyWith(routeState: RequestState.success, route: route),
      ),
    );
  }

  void _onStepBack(StepBackEvent event, Emitter<RidePlanState> emit) {
    // The place chosen before is under the pin again, ready to confirm.
    switch (state.step) {
      case RidePlanStep.pickup:
        return;
      case RidePlanStep.destination:
        emit(
          RidePlanState(place: state.pickup, placeState: RequestState.success),
        );
      case RidePlanStep.preview:
        emit(
          RidePlanState(
            step: RidePlanStep.destination,
            pickup: state.pickup,
            place: state.destination,
            placeState: RequestState.success,
          ),
        );
    }
  }
}
