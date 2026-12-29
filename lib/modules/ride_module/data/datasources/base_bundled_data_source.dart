import '../models/landmark_model.dart';
import '../models/ride_route_model.dart';

/// Data that ships inside the app.
abstract interface class BaseBundledDataSource {
  Future<List<LandmarkModel>> getLandmarks();

  /// The demo trip, saved from a real answer of the routing server.
  Future<RideRouteModel> getDemoRoute();
}
