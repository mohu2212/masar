/// Where a trip lives in the Realtime Database. The rules in
/// `database.rules.json` guard the same places.
abstract final class TripPaths {
  static const trips = 'trips';

  static const riderId = 'riderId';
  static const createdAt = 'createdAt';

  static String trip(String tripId) => '$trips/$tripId';

  /// Set once, by the captain who takes the trip.
  static String captainId(String tripId) => '${trip(tripId)}/captainId';

  /// The newest report only. Each one replaces the last.
  static String location(String tripId) => '${trip(tripId)}/location';

  /// Kept by the SDK on the phone: whether this connection is open.
  static const connected = '.info/connected';
}
