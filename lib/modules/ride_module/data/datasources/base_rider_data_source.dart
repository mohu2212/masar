import '../models/captain_update_model.dart';

/// The rider's connection to the live feed.
abstract interface class BaseRiderDataSource {
  /// Opens a trip and returns its id.
  Future<String> createTrip();

  Future<void> deleteTrip(String tripId);

  /// The captain's last report, then every new one.
  Stream<CaptainUpdateModel> watchLocation(String tripId);

  /// Whether this connection is open, starting with its current state.
  Stream<bool> watchConnection();

  /// Opens the connection again. Completes once it is open, throws when that
  /// takes too long.
  Future<void> connect();

  /// Closes this connection only. The captain's stays open.
  Future<void> disconnect();
}
