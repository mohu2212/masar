import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:masar/core/errors/failures.dart';
import 'package:masar/core/geo/geo_point.dart';
import 'package:masar/modules/ride_module/domain/entities/landmark_entity.dart';
import 'package:masar/modules/ride_module/domain/entities/road_point_entity.dart';
import 'package:masar/modules/ride_module/domain/repository/base_place_repository.dart';

import 'ride_fixtures.dart';

/// Knows the two places of the demo trip.
class FakePlaceRepository implements BasePlaceRepository {
  final lookups = <GeoPoint>[];

  /// How long the server takes to answer.
  Duration delay = Duration.zero;

  @override
  Future<Either<Failure, List<RoadPointEntity>>> getNearestRoads(
    GeoPoint point,
  ) async {
    lookups.add(point);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    return Right([RoadPointEntity(point: point)]);
  }

  @override
  Future<Either<Failure, List<LandmarkEntity>>> getLandmarks() async {
    return const Right([
      LandmarkEntity(
        name: 'برج المملكة',
        area: 'العليا',
        point: kingdomTower,
        radiusMeters: 160,
      ),
      LandmarkEntity(
        name: 'المتحف الوطني',
        area: 'المربع',
        point: nationalMuseum,
        radiusMeters: 130,
      ),
    ]);
  }
}
