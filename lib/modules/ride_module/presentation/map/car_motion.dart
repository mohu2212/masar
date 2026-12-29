import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import '../../../../core/geo/geo_math.dart';
import '../../../../core/geo/route_path.dart';
import 'car_pose.dart';

/// Turns one update a second into smooth movement.
///
/// It animates a single number, the distance along the route, and reads the
/// position and the heading off the route. The car therefore follows every
/// bend, even while it catches up after a lost connection.
class CarMotion {
  CarMotion({required TickerProvider vsync}) {
    _ticker = vsync.createTicker(_onTick);
  }

  /// A little longer than the gap between two updates, so the car is still
  /// rolling when the next one arrives.
  static const glideTime = Duration(milliseconds: 1150);

  /// How long the car takes to make up for a silence.
  static const catchUpTime = Duration(milliseconds: 1600);

  /// About 30 poses a second. Every pose costs a round of messages to the
  /// native map, and the eye does not see the difference.
  static const _shortestFrame = Duration(milliseconds: 30);

  /// How quickly the car takes over the direction of the road.
  static const _turnTime = Duration(milliseconds: 120);

  static const _straightEnough = 0.5;

  late final Ticker _ticker;
  final _pose = ValueNotifier<CarPose?>(null);

  /// Null until the first update of a trip.
  ValueListenable<CarPose?> get pose => _pose;

  RoutePath? _path;
  Duration _lastFrame = Duration.zero;

  // The stretch between the last two updates.
  double _from = 0;
  double _to = 0;
  Duration _glided = glideTime;

  // What the car still has to make up for.
  double _gap = 0;
  Duration _caughtUp = catchUpTime;

  bool _isHeld = false;

  /// Drives to [distance] on [path]. The first call of a trip puts the car
  /// there at once; a call after [hold] catches up with it.
  void driveTo(double distance, {required RoutePath path}) {
    final shown = _pose.value;
    if (shown == null || path != _path) {
      _path = path;
      _from = _to = distance;
      _glided = glideTime;
      _gap = 0;
      _isHeld = false;
      _pose.value = CarPose(
        distance: distance,
        point: path.pointAt(distance),
        heading: path.headingAt(distance),
      );
      return;
    }
    if (_isHeld) {
      _isHeld = false;
      _from = distance;
      _gap = distance - shown.distance;
      _caughtUp = Duration.zero;
    } else {
      _from = _glidePosition;
    }
    _to = distance;
    _glided = Duration.zero;
    if (!_ticker.isActive) {
      _lastFrame = Duration.zero;
      unawaited(_ticker.start());
    }
  }

  /// Stops the car where it is drawn.
  void hold() {
    _ticker.stop();
    _isHeld = true;
  }

  /// Takes the car off the map.
  void clear() {
    _ticker.stop();
    _path = null;
    _pose.value = null;
  }

  void dispose() {
    _ticker.dispose();
    _pose.dispose();
  }

  double get _glidePosition =>
      _from + (_to - _from) * _progress(_glided, glideTime);

  void _onTick(Duration elapsed) {
    final path = _path;
    final shown = _pose.value;
    final frame = elapsed - _lastFrame;
    if (path == null || shown == null || frame < _shortestFrame) return;
    _lastFrame = elapsed;
    _glided += frame;
    _caughtUp += frame;

    final caughtUp = Curves.easeOutCubic.transform(
      _progress(_caughtUp, catchUpTime),
    );
    final distance = _glidePosition - _gap * (1 - caughtUp);
    final turn = shortestTurn(
      from: shown.heading,
      to: path.headingAt(distance),
    );
    final share =
        1 - math.exp(-frame.inMicroseconds / _turnTime.inMicroseconds);
    _pose.value = CarPose(
      distance: distance,
      point: path.pointAt(distance),
      heading: normalizeDegrees(shown.heading + turn * share),
    );

    // Nothing left to animate until the next update.
    if (_glided >= glideTime &&
        _caughtUp >= catchUpTime &&
        turn.abs() < _straightEnough) {
      _ticker.stop();
    }
  }

  static double _progress(Duration elapsed, Duration total) =>
      math.min(1, elapsed.inMicroseconds / total.inMicroseconds);
}
