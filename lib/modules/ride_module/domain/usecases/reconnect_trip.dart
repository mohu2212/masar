import 'package:either_dart/either.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/base_usecase.dart';
import '../repository/base_trip_repository.dart';

/// Tries to restore the connection now instead of waiting for the next
/// automatic attempt.
class ReconnectTrip extends BaseUseCase<void, NoParameters> {
  const ReconnectTrip(this._repository);

  final BaseTripRepository _repository;

  @override
  Future<Either<Failure, void>> call(NoParameters params) =>
      _repository.reconnect();
}
