import 'package:either_dart/either.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/geo/geo_point.dart';
import '../entities/ride_route_entity.dart';

abstract interface class BaseRouteRepository {
  Future<Either<Failure, RideRouteEntity>> getRoute({
    required GeoPoint from,
    required GeoPoint to,
  });
}
