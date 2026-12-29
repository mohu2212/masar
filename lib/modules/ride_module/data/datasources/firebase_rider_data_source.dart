import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../../../core/data/remote/firebase_connection.dart';
import '../../../../core/data/remote/firebase_error_mapper.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/captain_update_model.dart';
import 'base_rider_data_source.dart';
import 'trip_paths.dart';

/// The rider's side of a trip in the Realtime Database.
class FirebaseRiderDataSource implements BaseRiderDataSource {
  const FirebaseRiderDataSource(this._connection);

  final FirebaseConnection _connection;

  @override
  Future<String> createTrip() async {
    final (:database, :userId) = await FirebaseErrorMapper.guard(
      _connection.open,
    );
    final trip = database.ref(TripPaths.trips).push();
    try {
      await FirebaseErrorMapper.guard(
        () => trip.set({
          TripPaths.riderId: userId,
          TripPaths.createdAt: ServerValue.timestamp,
        }),
      );
    } on NetworkException {
      // The write is still waiting for the network. Sent later, it would open
      // a trip nobody rides.
      await database.purgeOutstandingWrites();
      rethrow;
    }
    // Only the root of the database has no key.
    return trip.key!;
  }

  @override
  Future<void> deleteTrip(String tripId) {
    return FirebaseErrorMapper.guard(() async {
      final (:database, userId: _) = await _connection.open();
      await database.ref(TripPaths.trip(tripId)).remove();
    });
  }

  @override
  Stream<CaptainUpdateModel> watchLocation(String tripId) {
    return _watch(TripPaths.location(tripId))
        .where((report) => report is Map)
        .map((report) => CaptainUpdateModel.fromMap(report! as Map));
  }

  @override
  Stream<bool> watchConnection() =>
      _watch(TripPaths.connected).map((isConnected) => isConnected == true);

  @override
  Future<void> connect() {
    return FirebaseErrorMapper.guard(() async {
      final (:database, userId: _) = await _connection.open();
      // Left alone, the SDK waits longer after every failed attempt. Closing
      // the connection first makes it try right now.
      await database.goOffline();
      await database.goOnline();
      await watchConnection().firstWhere((isConnected) => isConnected);
    });
  }

  @override
  Future<void> disconnect() {
    return FirebaseErrorMapper.guard(() async {
      final (:database, userId: _) = await _connection.open();
      await database.goOffline();
    });
  }

  /// The value at [path], then every change of it.
  Stream<Object?> _watch(String path) async* {
    try {
      final (:database, userId: _) = await _connection.open();
      yield* database.ref(path).onValue.map((event) => event.snapshot.value);
    } on FirebaseException catch (error) {
      throw FirebaseErrorMapper.map(error);
    }
  }
}
