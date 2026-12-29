import 'package:either_dart/either.dart';

import '../../../../core/errors/failures.dart';
import '../entities/trip_entity.dart';

/// The captain's side of a trip.
///
/// Separate from the rider's side on purpose: in a real product this lives in
/// another app, and here it runs on its own connection.
abstract interface class BaseCaptainRepository {
  /// Joins the trip and drives its route until the destination.
  Future<Either<Failure, void>> drive(TripEntity trip);

  Future<Either<Failure, void>> stop();
}
