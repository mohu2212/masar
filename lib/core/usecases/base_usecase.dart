import 'package:either_dart/either.dart';
import 'package:equatable/equatable.dart';

import '../errors/failures.dart';

/// One business action that completes once.
abstract class BaseUseCase<T, Params> {
  const BaseUseCase();

  Future<Either<Failure, T>> call(Params params);
}

/// One business action that emits over time.
abstract class BaseStreamUseCase<T, Params> {
  const BaseStreamUseCase();

  Stream<Either<Failure, T>> call(Params params);
}

/// For use cases that need no input.
final class NoParameters extends Equatable {
  const NoParameters();

  @override
  List<Object?> get props => const [];
}
