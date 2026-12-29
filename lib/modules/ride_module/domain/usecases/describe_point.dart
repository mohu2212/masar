import '../../../../core/geo/geo_math.dart';
import '../../../../core/geo/geo_point.dart';
import '../entities/landmark_entity.dart';
import '../entities/place_entity.dart';
import '../entities/road_point_entity.dart';
import '../repository/base_place_repository.dart';

/// Finds a readable name for a point, and the spot where a car can stop.
///
/// It returns a place rather than an `Either` because it cannot fail: without
/// the network the landmarks still answer, and without those the point is
/// simply unnamed. Choosing a place is never blocked.
class DescribePoint {
  const DescribePoint(this._repository);

  final BasePlaceRepository _repository;

  /// How far from the edge of a landmark "near" still makes sense.
  static const _nearMeters = 1000.0;

  Future<PlaceEntity> call(GeoPoint point) async {
    final (roadsResult, landmarksResult) = await (
      _repository.getNearestRoads(point),
      _repository.getLandmarks(),
    ).wait;
    final roads = roadsResult.fold(
      (_) => const <RoadPointEntity>[],
      (roads) => roads,
    );
    final landmarks = landmarksResult.fold(
      (_) => const <LandmarkEntity>[],
      (landmarks) => landmarks,
    );

    PlaceEntity place(PlaceMatch match, {String? name, String? area}) {
      return PlaceEntity(
        point: point,
        roadPoint: roads.firstOrNull?.point ?? point,
        match: match,
        name: name,
        area: area,
      );
    }

    if (_landmarkAt(point, landmarks) case final landmark?) {
      return place(
        PlaceMatch.landmark,
        name: landmark.name,
        area: landmark.area,
      );
    }
    // Many Riyadh roads have no name, so the second or third road may be the
    // one worth showing. The car still stops on the first.
    final street = roads.map((road) => road.streetName).nonNulls.firstOrNull;
    if (street != null) return place(PlaceMatch.street, name: street);

    if (_landmarkNear(point, landmarks) case final landmark?) {
      return place(
        PlaceMatch.nearLandmark,
        name: landmark.name,
        area: landmark.area,
      );
    }
    return place(PlaceMatch.unnamed);
  }

  /// The landmark [point] is on. Sites overlap, so the one it is deepest
  /// inside of, relative to its size, wins.
  LandmarkEntity? _landmarkAt(GeoPoint point, List<LandmarkEntity> landmarks) {
    return _closest(landmarks, limit: 1, (landmark) {
      return distanceBetween(point, landmark.point) / landmark.radiusMeters;
    });
  }

  LandmarkEntity? _landmarkNear(
    GeoPoint point,
    List<LandmarkEntity> landmarks,
  ) {
    return _closest(landmarks, limit: _nearMeters, (landmark) {
      return distanceBetween(point, landmark.point) - landmark.radiusMeters;
    });
  }

  LandmarkEntity? _closest(
    List<LandmarkEntity> landmarks,
    double Function(LandmarkEntity landmark) measure, {
    required double limit,
  }) {
    LandmarkEntity? best;
    var bestMeasure = limit;
    for (final landmark in landmarks) {
      final value = measure(landmark);
      if (value <= bestMeasure) {
        best = landmark;
        bestMeasure = value;
      }
    }
    return best;
  }
}
