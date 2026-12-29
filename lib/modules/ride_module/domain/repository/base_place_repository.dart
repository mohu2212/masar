import 'package:either_dart/either.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/geo/geo_point.dart';
import '../entities/landmark_entity.dart';
import '../entities/road_point_entity.dart';

/// Facts about the ground around a point.
abstract interface class BasePlaceRepository {
  /// Spots on the closest roads, nearest first. Never empty when it succeeds.
  Future<Either<Failure, List<RoadPointEntity>>> getNearestRoads(
    GeoPoint point,
  );

  Future<Either<Failure, List<LandmarkEntity>>> getLandmarks();
}
