import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:masar/core/errors/failures.dart';
import 'package:masar/modules/ride_module/domain/entities/captain_update_entity.dart';
import 'package:masar/modules/ride_module/domain/entities/ride_route_entity.dart';
import 'package:masar/modules/ride_module/domain/entities/trip_entity.dart';
import 'package:masar/modules/ride_module/domain/repository/base_outage_repository.dart';
import 'package:masar/modules/ride_module/domain/repository/base_trip_repository.dart';

import 'ride_fixtures.dart';

/// A live feed driven by hand.
class FakeTripRepository implements BaseTripRepository, BaseOutageRepository {
  final updates =
      StreamController<Either<Failure, CaptainUpdateEntity>>.broadcast();
  final connection = StreamController<Either<Failure, bool>>.broadcast();

  Either<Failure, void> startResult = const Right(null);
  Either<Failure, void> reconnectResult = const Right(null);

  int reconnects = 0;
  int outages = 0;
  final endedTrips = <String>[];

  void report(CaptainUpdateEntity update) => updates.add(Right(update));
  void setConnected(bool isConnected) => connection.add(Right(isConnected));

  @override
  Future<Either<Failure, TripEntity>> startTrip(RideRouteEntity route) async =>
      startResult.map((_) => cornerTrip);

  @override
  Stream<Either<Failure, CaptainUpdateEntity>> watchUpdates(TripEntity trip) =>
      updates.stream;

  @override
  Stream<Either<Failure, bool>> watchConnection() => connection.stream;

  @override
  Future<Either<Failure, void>> reconnect() async {
    reconnects++;
    return reconnectResult;
  }

  @override
  Future<Either<Failure, void>> cutConnection() async {
    outages++;
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> endTrip(TripEntity trip) async {
    endedTrips.add(trip.id);
    return const Right(null);
  }
}
