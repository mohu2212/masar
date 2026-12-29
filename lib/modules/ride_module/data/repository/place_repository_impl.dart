import 'package:either_dart/either.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/errors/safe_call.dart';
import '../../../../core/geo/geo_point.dart';
import '../../domain/entities/landmark_entity.dart';
import '../../domain/entities/road_point_entity.dart';
import '../../domain/repository/base_place_repository.dart';
import '../datasources/base_bundled_data_source.dart';
import '../datasources/base_osrm_data_source.dart';

class PlaceRepositoryImpl implements BasePlaceRepository {
  PlaceRepositoryImpl({required this._osrm, required this._bundled});

  final BaseOsrmDataSource _osrm;
  final BaseBundledDataSource _bundled;

  List<LandmarkEntity>? _landmarks;

  @override
  Future<Either<Failure, List<RoadPointEntity>>> getNearestRoads(
    GeoPoint point,
  ) {
    return safeCall(() async {
      final roads = await _osrm.getNearestRoads(point);
      return [for (final road in roads) road.toEntity()];
    });
  }

  @override
  Future<Either<Failure, List<LandmarkEntity>>> getLandmarks() {
    return safeCall(() async {
      return _landmarks ??= [
        for (final landmark in await _bundled.getLandmarks())
          landmark.toEntity(),
      ];
    });
  }
}
