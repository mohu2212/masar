import 'dart:async';

import '../models/captain_update_model.dart';
import 'base_captain_data_source.dart';
import 'base_rider_data_source.dart';

/// The live feed in memory, for running the app without a backend.
///
/// It behaves like the real one where it matters: the captain's reports keep
/// arriving while the rider is disconnected, and the rider gets only the
/// newest of them on return.
class LocalTripDataSource
    implements BaseRiderDataSource, BaseCaptainDataSource {
  LocalTripDataSource();

  static const _tripId = 'local-trip';

  /// A connection never opens in zero time.
  static const _connectTime = Duration(milliseconds: 600);

  late final _locations = StreamController<CaptainUpdateModel>.broadcast(
    onListen: () {
      _delivered = null;
      _deliver();
    },
  );
  final _connection = StreamController<bool>.broadcast();

  CaptainUpdateModel? _newest;
  CaptainUpdateModel? _delivered;
  bool _isConnected = true;

  @override
  Future<String> createTrip() async {
    _newest = null;
    _setConnected(true);
    return _tripId;
  }

  @override
  Future<void> deleteTrip(String tripId) async => _newest = null;

  @override
  Stream<CaptainUpdateModel> watchLocation(String tripId) => _locations.stream;

  @override
  Stream<bool> watchConnection() async* {
    yield _isConnected;
    yield* _connection.stream;
  }

  @override
  Future<void> connect() async {
    if (_isConnected) return;
    await Future<void>.delayed(_connectTime);
    _setConnected(true);
    _deliver();
  }

  @override
  Future<void> disconnect() async => _setConnected(false);

  @override
  Future<void> joinTrip(String tripId) async {}

  @override
  Future<void> sendLocation(String tripId, CaptainUpdateModel update) async {
    _newest = update;
    _deliver();
  }

  void _setConnected(bool isConnected) {
    if (isConnected == _isConnected) return;
    _isConnected = isConnected;
    _connection.add(isConnected);
  }

  void _deliver() {
    final newest = _newest;
    if (!_isConnected || newest == null || identical(newest, _delivered)) {
      return;
    }
    _delivered = newest;
    _locations.add(newest);
  }
}
