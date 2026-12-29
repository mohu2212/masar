import 'package:either_dart/either.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/base_usecase.dart';
import '../repository/base_outage_repository.dart';

/// Cuts the rider's connection for real, for demos.
class SimulateOutage extends BaseUseCase<void, NoParameters> {
  const SimulateOutage(this._repository);

  final BaseOutageRepository _repository;

  @override
  Future<Either<Failure, void>> call(NoParameters params) =>
      _repository.cutConnection();
}
