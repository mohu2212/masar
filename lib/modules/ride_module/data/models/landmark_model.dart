import '../../../../core/geo/geo_point.dart';
import '../../domain/entities/landmark_entity.dart';

/// One entry of `assets/data/landmarks.json`.
class LandmarkModel {
  const LandmarkModel({
    required this.name,
    required this.area,
    required this.latitude,
    required this.longitude,
    required this.radius,
  });

  factory LandmarkModel.fromJson(Map<String, dynamic> json) {
    return LandmarkModel(
      name: json['name'] as String,
      area: json['area'] as String?,
      latitude: (json['lat'] as num).toDouble(),
      longitude: (json['lng'] as num).toDouble(),
      radius: (json['radius'] as num).toDouble(),
    );
  }

  final String name;
  final String? area;
  final double latitude;
  final double longitude;
  final double radius;

  LandmarkEntity toEntity() => LandmarkEntity(
    name: name,
    area: area,
    point: GeoPoint(latitude: latitude, longitude: longitude),
    radiusMeters: radius,
  );
}
