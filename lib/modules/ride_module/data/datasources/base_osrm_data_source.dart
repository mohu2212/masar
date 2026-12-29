import '../../../../core/geo/geo_point.dart';
import '../models/ride_route_model.dart';
import '../models/road_point_model.dart';

/// The routing server: where the roads are, and how to drive between them.
abstract interface class BaseOsrmDataSource {
  Future<List<RoadPointModel>> getNearestRoads(GeoPoint point);

  Future<RideRouteModel> getRoute({
    required GeoPoint from,
    required GeoPoint to,
  });
}
