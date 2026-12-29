import 'package:either_dart/either.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/base_usecase.dart';
import '../entities/ride_route_entity.dart';
import '../entities/trip_entity.dart';
import '../repository/base_captain_repository.dart';
import '../repository/base_trip_repository.dart';

/// Opens a trip and sends the captain on the way.
class StartTrip extends BaseUseCase<TripEntity, RideRouteEntity> {
  const StartTrip({required this._trips, required this._captain});

  final BaseTripRepository _trips;
  final BaseCaptainRepository _captain;

  @override
  Future<Either<Failure, TripEntity>> call(RideRouteEntity route) async {
    final opened = await _trips.startTrip(route);
    return opened.thenAsync((trip) async {
      final driving = await _captain.drive(trip);
      if (driving case Left(value: final failure)) {
        // Nobody will drive it: do not leave an open trip behind.
        await _trips.endTrip(trip);
        return Left(failure);
      }
      return Right(trip);
    });
  }
}
