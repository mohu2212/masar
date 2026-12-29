import 'package:either_dart/either.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/base_usecase.dart';
import '../entities/trip_entity.dart';
import '../repository/base_captain_repository.dart';
import '../repository/base_trip_repository.dart';

/// Stops the captain and removes the trip.
class EndTrip extends BaseUseCase<void, TripEntity> {
  const EndTrip({required this._trips, required this._captain});

  final BaseTripRepository _trips;
  final BaseCaptainRepository _captain;

  @override
  Future<Either<Failure, void>> call(TripEntity trip) async {
    // The captain first, or a last report would write to a removed trip.
    final stopped = await _captain.stop();
    final ended = await _trips.endTrip(trip);
    return stopped.isLeft ? stopped : ended;
  }
}
