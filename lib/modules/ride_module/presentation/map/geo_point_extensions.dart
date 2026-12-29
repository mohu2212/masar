import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/geo/geo_point.dart';

/// The border between our points and the map's. No other layer crosses it.
extension GeoPointToLatLng on GeoPoint {
  LatLng toLatLng() => LatLng(latitude, longitude);
}

extension LatLngToGeoPoint on LatLng {
  GeoPoint toGeoPoint() => GeoPoint(latitude: latitude, longitude: longitude);
}

extension GeoPointsToBounds on Iterable<GeoPoint> {
  /// The smallest box around the points. Riyadh is nowhere near the date
  /// line, so west is always the smaller longitude.
  LatLngBounds toLatLngBounds() {
    var (south, north) = (first.latitude, first.latitude);
    var (west, east) = (first.longitude, first.longitude);
    for (final GeoPoint(:latitude, :longitude) in this) {
      if (latitude < south) south = latitude;
      if (latitude > north) north = latitude;
      if (longitude < west) west = longitude;
      if (longitude > east) east = longitude;
    }
    return LatLngBounds(
      southwest: LatLng(south, west),
      northeast: LatLng(north, east),
    );
  }
}
