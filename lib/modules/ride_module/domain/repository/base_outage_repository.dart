import 'package:either_dart/either.dart';

import '../../../../core/errors/failures.dart';

/// Cuts the rider's connection on demand, to show how the app recovers.
abstract interface class BaseOutageRepository {
  Future<Either<Failure, void>> cutConnection();
}
