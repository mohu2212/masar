import '../geo/geo_math.dart';
import '../geo/geo_point.dart';

/// The city this app works in, and the trip it suggests.
abstract final class Riyadh {
  static const kingdomTower = GeoPoint(latitude: 24.7114, longitude: 46.6744);
  static const nationalMuseum = GeoPoint(latitude: 24.6473, longitude: 46.7107);

  static const southWest = GeoPoint(latitude: 24.45, longitude: 46.35);
  static const northEast = GeoPoint(latitude: 25.05, longitude: 47.05);

  static const _sameAreaMeters = 2000.0;

  /// Where the map goes to ask for the destination. Starting from the museum
  /// itself, the way back makes more sense.
  static GeoPoint suggestedDestinationFrom(GeoPoint pickup) {
    final isNearMuseum =
        distanceBetween(pickup, nationalMuseum) < _sameAreaMeters;
    return isNearMuseum ? kingdomTower : nationalMuseum;
  }
}
