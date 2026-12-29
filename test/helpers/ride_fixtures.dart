import 'package:masar/core/geo/geo_point.dart';
import 'package:masar/core/geo/route_path.dart';
import 'package:masar/modules/ride_module/data/simulation/demo_captain.dart';
import 'package:masar/modules/ride_module/domain/entities/captain_update_entity.dart';
import 'package:masar/modules/ride_module/domain/entities/place_entity.dart';
import 'package:masar/modules/ride_module/domain/entities/ride_route_entity.dart';
import 'package:masar/modules/ride_module/domain/entities/trip_entity.dart';

const kingdomTower = GeoPoint(latitude: 24.7114, longitude: 46.6744);
const nationalMuseum = GeoPoint(latitude: 24.6473, longitude: 46.7107);

/// A route with one corner: about a kilometer south, then a kilometer east.
final cornerPath = RoutePath(const [
  GeoPoint(latitude: 24.7000, longitude: 46.7000),
  GeoPoint(latitude: 24.6910, longitude: 46.7000),
  GeoPoint(latitude: 24.6910, longitude: 46.7099),
]);

/// Ten minutes long, so one tenth of the way is one minute.
final cornerRoute = RideRouteEntity(
  path: cornerPath,
  distanceMeters: 2000,
  duration: const Duration(minutes: 10),
  mainStreet: 'شارع العليا',
);

/// The same road at another speed.
RideRouteEntity cornerRouteLasting(Duration duration) =>
    RideRouteEntity(path: cornerPath, distanceMeters: 2000, duration: duration);

final cornerTrip = TripEntity(
  id: 'trip',
  sessionId: 'session',
  route: cornerRoute,
  captain: demoCaptain,
);

const pickupPlace = PlaceEntity(
  point: kingdomTower,
  roadPoint: kingdomTower,
  match: PlaceMatch.landmark,
  name: 'برج المملكة',
  area: 'العليا',
);

const destinationPlace = PlaceEntity(
  point: nationalMuseum,
  roadPoint: nationalMuseum,
  match: PlaceMatch.landmark,
  name: 'المتحف الوطني',
  area: 'المربع',
);

/// A captain's report from [fraction] of [cornerRoute].
CaptainUpdateEntity reportAt(
  double fraction, {
  required int sequence,
  String sessionId = 'session',
  TripStatus status = TripStatus.onTheWay,
}) {
  final distance = cornerPath.length * fraction;
  return CaptainUpdateEntity(
    sessionId: sessionId,
    sequence: sequence,
    position: cornerPath.pointAt(distance),
    heading: cornerPath.headingAt(distance),
    capturedAt: DateTime(2026),
    status: status,
  );
}
