import 'package:equatable/equatable.dart';

import '../../../../core/geo/geo_point.dart';

/// A well-known place, used to name points the routing server cannot name.
class LandmarkEntity extends Equatable {
  const LandmarkEntity({
    required this.name,
    required this.point,
    required this.radiusMeters,
    this.area,
  });

  final String name;
  final String? area;
  final GeoPoint point;

  /// Roughly half the size of the site: a mall is not a dot.
  final double radiusMeters;

  @override
  List<Object?> get props => [name, area, point, radiusMeters];
}
