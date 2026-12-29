import 'package:either_dart/either.dart';

import '../../../../core/errors/either_stream.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/safe_call.dart';
import '../../domain/entities/captain_update_entity.dart';
import '../../domain/entities/ride_route_entity.dart';
import '../../domain/entities/trip_entity.dart';
import '../../domain/repository/base_outage_repository.dart';
import '../../domain/repository/base_trip_repository.dart';
import '../datasources/base_rider_data_source.dart';
import '../simulation/demo_captain.dart';

/// The rider's side of the live feed, whichever feed it is.
class TripRepositoryImpl implements BaseTripRepository, BaseOutageRepository {
  const TripRepositoryImpl(this._rider, {this._now = DateTime.now});

  final BaseRiderDataSource _rider;
  final DateTime Function() _now;

  @override
  Future<Either<Failure, TripEntity>> startTrip(RideRouteEntity route) {
    return safeCall(() async {
      return TripEntity(
        id: await _rider.createTrip(),
        sessionId: '${_now().microsecondsSinceEpoch}',
        route: route,
        captain: demoCaptain,
      );
    });
  }

  @override
  Stream<Either<Failure, CaptainUpdateEntity>> watchUpdates(TripEntity trip) {
    return _rider.watchLocation(trip.id).toEither((model) => model.toEntity());
  }

  @override
  Stream<Either<Failure, bool>> watchConnection() {
    return _rider.watchConnection().toEither((isConnected) => isConnected);
  }

  @override
  Future<Either<Failure, void>> reconnect() => safeCall(_rider.connect);

  @override
  Future<Either<Failure, void>> cutConnection() => safeCall(_rider.disconnect);

  @override
  Future<Either<Failure, void>> endTrip(TripEntity trip) =>
      safeCall(() => _rider.deleteTrip(trip.id));
}
