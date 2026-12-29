import '../../../../core/geo/geo_point.dart';
import '../../domain/entities/road_point_entity.dart';
import 'osrm_coordinate.dart';

/// One snapped spot of an OSRM `nearest` answer.
class RoadPointModel {
  const RoadPointModel({required this.point, required this.streetName});

  factory RoadPointModel.fromJson(Map<String, dynamic> json) {
    return RoadPointModel(
      point: OsrmCoordinate.parse(json['location']),
      streetName: json['name'] as String? ?? '',
    );
  }

  final GeoPoint point;

  /// Empty for a road without a name.
  final String streetName;

  RoadPointEntity toEntity() => RoadPointEntity(
    point: point,
    streetName: streetName.isEmpty ? null : streetName,
  );
}
