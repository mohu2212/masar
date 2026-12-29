import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:masar/core/errors/failures.dart';
import 'package:masar/core/geo/geo_point.dart';
import 'package:masar/modules/ride_module/domain/entities/ride_route_entity.dart';
import 'package:masar/modules/ride_module/domain/repository/base_route_repository.dart';

import 'ride_fixtures.dart';

class FakeRouteRepository implements BaseRouteRepository {
  Either<Failure, RideRouteEntity> result = Right(cornerRoute);

  /// How long the server takes to answer.
  Duration delay = Duration.zero;
  int requests = 0;

  @override
  Future<Either<Failure, RideRouteEntity>> getRoute({
    required GeoPoint from,
    required GeoPoint to,
  }) async {
    requests++;
    final answer = result;
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    return answer;
  }
}
