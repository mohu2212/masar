import '../../domain/entities/captain_update_entity.dart';
import '../../domain/entities/trip_entity.dart';

/// Where the captain is at any moment of a simulated trip.
///
/// The position depends only on the time since the start. A phone that slept
/// for ten seconds finds the captain ten seconds further, as in real life.
class SimulatedDrive {
  SimulatedDrive(this.trip) : playTime = _playTimeOf(trip.route.duration);

  final TripEntity trip;

  /// How long the whole trip takes on screen.
  final Duration playTime;

  /// A ten-minute ride plays in about 75 seconds.
  static const _speedUp = 8;
  static const _shortest = Duration(seconds: 20);
  static const _longest = Duration(minutes: 2);

  /// The captain stops at the door before ending the trip. The car on the
  /// rider's map is about a second behind, so it needs the time to get there.
  static const _stopAtDestination = Duration(seconds: 2);

  CaptainUpdateEntity reportAt(
    Duration elapsed, {
    required int sequence,
    required DateTime capturedAt,
  }) {
    final path = trip.route.path;
    final share = elapsed.inMicroseconds / playTime.inMicroseconds;
    final distance = path.length * share.clamp(0.0, 1.0);
    return CaptainUpdateEntity(
      sessionId: trip.sessionId,
      sequence: sequence,
      position: path.pointAt(distance),
      heading: path.headingAt(distance),
      capturedAt: capturedAt,
      status: elapsed >= playTime + _stopAtDestination
          ? TripStatus.arrived
          : TripStatus.onTheWay,
    );
  }

  static Duration _playTimeOf(Duration duration) {
    final time = duration ~/ _speedUp;
    if (time < _shortest) return _shortest;
    return time > _longest ? _longest : time;
  }
}
