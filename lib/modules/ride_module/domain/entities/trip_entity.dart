import 'package:equatable/equatable.dart';

import 'captain_entity.dart';
import 'ride_route_entity.dart';

/// A trip in progress.
class TripEntity extends Equatable {
  const TripEntity({
    required this.id,
    required this.sessionId,
    required this.route,
    required this.captain,
  });

  final String id;

  /// Identifies one run of the captain's app on this trip. Updates left over
  /// from an earlier run carry another one and are ignored.
  final String sessionId;

  final RideRouteEntity route;
  final CaptainEntity captain;

  @override
  List<Object?> get props => [id, sessionId, route, captain];
}
