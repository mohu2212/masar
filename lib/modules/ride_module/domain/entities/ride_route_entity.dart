import 'package:equatable/equatable.dart';

import '../../../../core/geo/route_path.dart';
import 'trip_progress_entity.dart';

/// A drivable route between the pickup and the destination.
class RideRouteEntity extends Equatable {
  const RideRouteEntity({
    required this.path,
    required this.distanceMeters,
    required this.duration,
    this.mainStreet,
  });

  final RoutePath path;

  /// Driving distance and time as the routing server measured them.
  final double distanceMeters;
  final Duration duration;

  /// The street with the longest stretch, when it has a name.
  final String? mainStreet;

  /// What is left after driving [distanceAlong] meters of [path].
  ///
  /// Distance is measured along the route, and time assumes the average speed
  /// of this very route rather than a made-up one.
  TripProgressEntity progressAt(double distanceAlong) {
    final fraction = (distanceAlong / path.length).clamp(0.0, 1.0);
    return TripProgressEntity(
      fraction: fraction,
      remainingMeters: distanceMeters * (1 - fraction),
      remainingTime: duration * (1 - fraction),
    );
  }

  @override
  List<Object?> get props => [path, distanceMeters, duration, mainStreet];
}
