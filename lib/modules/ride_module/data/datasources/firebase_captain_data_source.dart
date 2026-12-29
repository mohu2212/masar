import '../../../../core/data/remote/firebase_connection.dart';
import '../../../../core/data/remote/firebase_error_mapper.dart';
import '../models/captain_update_model.dart';
import 'base_captain_data_source.dart';
import 'trip_paths.dart';

/// The captain's side of a trip in the Realtime Database.
class FirebaseCaptainDataSource implements BaseCaptainDataSource {
  const FirebaseCaptainDataSource(this._connection);

  final FirebaseConnection _connection;

  @override
  Future<void> joinTrip(String tripId) {
    return FirebaseErrorMapper.guard(() async {
      final (:database, :userId) = await _connection.open();
      await database.ref(TripPaths.captainId(tripId)).set(userId);
    });
  }

  // No time limit: offline, the report waits, and the sender holds back the
  // next ones until it is through.
  @override
  Future<void> sendLocation(String tripId, CaptainUpdateModel update) async {
    final (:database, userId: _) = await _connection.open();
    await database.ref(TripPaths.location(tripId)).set(update.toMap());
  }
}
