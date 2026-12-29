import 'package:either_dart/either.dart';

import '../../../../core/errors/failures.dart';
import '../entities/captain_update_entity.dart';
import '../entities/ride_route_entity.dart';
import '../entities/trip_entity.dart';

/// The rider's side of a trip: open it, watch it, close it.
abstract interface class BaseTripRepository {
  Future<Either<Failure, TripEntity>> startTrip(RideRouteEntity route);

  /// The captain's reports as the network delivers them, in any order.
  Stream<Either<Failure, CaptainUpdateEntity>> watchUpdates(TripEntity trip);

  /// Whether this phone is connected to the live feed.
  ///
  /// True does not mean the captain is reachable, only that this phone is.
  Stream<Either<Failure, bool>> watchConnection();

  /// Drops the current connection attempt and opens a fresh one.
  Future<Either<Failure, void>> reconnect();

  Future<Either<Failure, void>> endTrip(TripEntity trip);
}
