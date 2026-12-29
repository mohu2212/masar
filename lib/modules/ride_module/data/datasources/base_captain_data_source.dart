import '../models/captain_update_model.dart';

/// The captain's connection to the live feed.
abstract interface class BaseCaptainDataSource {
  Future<void> joinTrip(String tripId);

  /// Completes when the feed has the report. While the captain is offline
  /// that means it does not complete.
  Future<void> sendLocation(String tripId, CaptainUpdateModel update);
}
