import 'package:equatable/equatable.dart';

import '../../../../core/geo/geo_point.dart';

/// What the captain says about the trip.
enum TripStatus { onTheWay, arrived }

/// One position report from the captain.
class CaptainUpdateEntity extends Equatable {
  const CaptainUpdateEntity({
    required this.sessionId,
    required this.sequence,
    required this.position,
    required this.heading,
    required this.capturedAt,
    required this.status,
  });

  final String sessionId;

  /// Grows by one with every report. The network may deliver reports late or
  /// twice, and only this number tells which one is newer.
  final int sequence;

  final GeoPoint position;

  /// Compass direction of the car, 0..360.
  final double heading;

  /// When the captain's phone measured it.
  final DateTime capturedAt;

  final TripStatus status;

  @override
  List<Object?> get props => [
    sessionId,
    sequence,
    position,
    heading,
    capturedAt,
    status,
  ];
}
