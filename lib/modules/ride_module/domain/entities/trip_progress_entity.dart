import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// How much of the trip is done and how much is left.
class TripProgressEntity extends Equatable {
  const TripProgressEntity({
    required this.fraction,
    required this.remainingMeters,
    required this.remainingTime,
  });

  /// 0 at the pickup, 1 at the destination.
  final double fraction;
  final double remainingMeters;
  final Duration remainingTime;

  /// Whole minutes left. Never below 1: the captain reports the arrival, the
  /// estimate does not.
  int get minutesLeft {
    final minutes = remainingTime.inSeconds / Duration.secondsPerMinute;
    return math.max(1, minutes.round());
  }

  @override
  List<Object?> get props => [fraction, remainingMeters, remainingTime];
}
