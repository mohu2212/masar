import 'package:equatable/equatable.dart';

import '../../../../core/geo/geo_point.dart';

/// A spot on a road close to a chosen point.
class RoadPointEntity extends Equatable {
  const RoadPointEntity({required this.point, this.streetName});

  final GeoPoint point;

  /// Null when the road has no name in the map data.
  final String? streetName;

  @override
  List<Object?> get props => [point, streetName];
}
