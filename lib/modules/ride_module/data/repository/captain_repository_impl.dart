import 'package:either_dart/either.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/errors/safe_call.dart';
import '../../domain/entities/trip_entity.dart';
import '../../domain/repository/base_captain_repository.dart';
import '../datasources/base_captain_data_source.dart';
import '../models/captain_update_model.dart';
import '../simulation/captain_simulator.dart';

/// The captain's side of the live feed, driven by a simulator.
class CaptainRepositoryImpl implements BaseCaptainRepository {
  const CaptainRepositoryImpl({required this._feed, required this._simulator});

  final BaseCaptainDataSource _feed;
  final CaptainSimulator _simulator;

  @override
  Future<Either<Failure, void>> drive(TripEntity trip) {
    return safeCall(() async {
      await _feed.joinTrip(trip.id);
      _simulator.start(
        trip,
        send: (update) =>
            _feed.sendLocation(trip.id, CaptainUpdateModel.fromEntity(update)),
      );
    });
  }

  @override
  Future<Either<Failure, void>> stop() =>
      safeCall(() async => _simulator.stop());
}
