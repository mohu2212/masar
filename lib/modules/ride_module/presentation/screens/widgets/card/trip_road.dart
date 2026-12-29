import 'dart:ui' show lerpDouble;

import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';

import '../../../../../../core/resources/tokens/app_tokens.dart';

/// What is known about the road of the trip.
enum TripRoad {
  /// It starts at the pickup and could lead anywhere.
  open,

  /// Both of its ends are chosen.
  planned,

  /// The routing server is looking for it.
  searching,

  /// It did not load.
  broken,

  /// It is found, and the car is on it.
  live,

  /// The car is on it, but the link to the captain is gone.
  lost,

  /// Driven to its end.
  done;

  /// On arrival the car stands where the pin was.
  bool get hasPin => this != open && this != done;
}

/// The colours and the dashes of a road. One look can turn into another, which
/// is how the dashes become a road when the route is found.
class RoadLook extends Equatable {
  const RoadLook({
    required this.driven,
    required this.ahead,
    required this.dash,
  });

  factory RoadLook.of(TripRoad road, AppTokens tokens) {
    final AppTokens(:colors, :sizes) = tokens;
    return switch (road) {
      TripRoad.open => RoadLook(
        driven: colors.sand,
        ahead: colors.roadOpen,
        dash: sizes.roadDash,
      ),
      TripRoad.planned || TripRoad.searching => RoadLook(
        driven: colors.sand,
        ahead: colors.sand,
        dash: sizes.roadDash,
      ),
      TripRoad.broken => RoadLook(
        driven: colors.sand,
        ahead: colors.roadAhead,
        dash: sizes.roadDash,
      ),
      TripRoad.live => RoadLook(
        driven: colors.sand,
        ahead: colors.roadAhead,
        dash: sizes.roadStep,
      ),
      TripRoad.lost => RoadLook(
        driven: colors.roadLost,
        ahead: colors.roadLostAhead,
        dash: sizes.roadStep,
      ),
      TripRoad.done => RoadLook(
        driven: colors.sand,
        ahead: colors.sand,
        dash: sizes.roadStep,
      ),
    };
  }

  /// The start of the road, and the part behind the car.
  final Color driven;
  final Color ahead;

  /// As long as a whole step, the dashes are one line.
  final double dash;

  @override
  List<Object?> get props => [driven, ahead, dash];
}

/// Turns one look into another. A tween has both of its ends before the first
/// step, and there is a colour between any two, so nothing here is null.
class RoadLookTween extends Tween<RoadLook> {
  RoadLookTween({super.begin, super.end});

  @override
  RoadLook lerp(double t) {
    final (begin, end) = (this.begin!, this.end!);
    return RoadLook(
      driven: Color.lerp(begin.driven, end.driven, t)!,
      ahead: Color.lerp(begin.ahead, end.ahead, t)!,
      dash: lerpDouble(begin.dash, end.dash, t)!,
    );
  }
}
