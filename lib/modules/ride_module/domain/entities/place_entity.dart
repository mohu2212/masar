import 'package:equatable/equatable.dart';

import '../../../../core/geo/geo_math.dart';
import '../../../../core/geo/geo_point.dart';

/// How a chosen point got its name.
enum PlaceMatch {
  /// The point is on a known landmark.
  landmark,

  /// The nearest named street.
  street,

  /// No street name, but a known landmark is close.
  nearLandmark,

  /// Nothing around has a name.
  unnamed,
}

/// A point the rider chose, with the best name we could find for it.
class PlaceEntity extends Equatable {
  const PlaceEntity({
    required this.point,
    required this.roadPoint,
    required this.match,
    this.name,
    this.area,
  });

  /// Where the pin was dropped.
  final GeoPoint point;

  /// The closest spot on a road, where a car can stop.
  final GeoPoint roadPoint;

  final PlaceMatch match;

  /// Null only for [PlaceMatch.unnamed].
  final String? name;

  /// The district, when it is known.
  final String? area;

  /// Below this a ride makes no sense, and the route is a few pixels long.
  static const _shortestRideMeters = 200.0;

  bool isTooCloseTo(PlaceEntity other) =>
      distanceBetween(point, other.point) < _shortestRideMeters;

  @override
  List<Object?> get props => [point, roadPoint, match, name, area];
}
