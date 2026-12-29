import 'package:either_dart/either.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/base_usecase.dart';
import '../entities/place_entity.dart';
import '../entities/ride_route_entity.dart';
import '../repository/base_route_repository.dart';

/// Finds the driving route between two chosen places.
class GetRideRoute extends BaseUseCase<RideRouteEntity, GetRideRouteParams> {
  const GetRideRoute(this._repository);

  final BaseRouteRepository _repository;

  @override
  Future<Either<Failure, RideRouteEntity>> call(GetRideRouteParams params) {
    return _repository.getRoute(
      from: params.pickup.roadPoint,
      to: params.destination.roadPoint,
    );
  }
}

class GetRideRouteParams extends Equatable {
  const GetRideRouteParams({required this.pickup, required this.destination});

  final PlaceEntity pickup;
  final PlaceEntity destination;

  @override
  List<Object?> get props => [pickup, destination];
}
