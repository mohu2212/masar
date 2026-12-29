import 'package:either_dart/either.dart';
import 'package:masar/core/errors/failures.dart';
import 'package:masar/modules/ride_module/domain/entities/trip_entity.dart';
import 'package:masar/modules/ride_module/domain/repository/base_captain_repository.dart';

class FakeCaptainRepository implements BaseCaptainRepository {
  Either<Failure, void> driveResult = const Right(null);
  int drives = 0;
  int stops = 0;

  @override
  Future<Either<Failure, void>> drive(TripEntity trip) async {
    drives++;
    return driveResult;
  }

  @override
  Future<Either<Failure, void>> stop() async {
    stops++;
    return const Right(null);
  }
}
