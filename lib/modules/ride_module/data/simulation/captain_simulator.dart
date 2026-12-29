import 'dart:async';

import '../../domain/entities/captain_update_entity.dart';
import '../../domain/entities/trip_entity.dart';
import 'newest_update_sender.dart';
import 'simulated_drive.dart';

/// Stands in for the captain's app: drives the route and reports the position
/// once a second.
class CaptainSimulator {
  CaptainSimulator({this._now = DateTime.now});

  static const reportInterval = Duration(seconds: 1);

  final DateTime Function() _now;

  Timer? _timer;
  NewestUpdateSender? _sender;

  void start(
    TripEntity trip, {
    required Future<void> Function(CaptainUpdateEntity update) send,
  }) {
    stop();
    final drive = SimulatedDrive(trip);
    final sender = _sender = NewestUpdateSender(send);
    final startedAt = _now();
    var sequence = 0;

    void report() {
      final time = _now();
      final update = drive.reportAt(
        time.difference(startedAt),
        sequence: sequence++,
        capturedAt: time,
      );
      sender.add(update);
      if (update.status == TripStatus.arrived) _timer?.cancel();
    }

    _timer = Timer.periodic(reportInterval, (_) => report());
    report();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _sender?.clear();
    _sender = null;
  }
}
