import 'package:equatable/equatable.dart';

import 'trip_progress_entity.dart';

/// Whether the captain's updates are reaching this phone.
enum TripLink { live, lost }

/// The trip as the rider knows it after the last accepted update.
class TripSnapshotEntity extends Equatable {
  const TripSnapshotEntity({
    required this.distanceAlong,
    required this.progress,
    required this.receivedAt,
    this.link = TripLink.live,
    this.hasArrived = false,
  });

  /// Position of the car as a distance from the start of the route.
  final double distanceAlong;
  final TripProgressEntity progress;

  /// When this phone accepted the update, by its own clock. The captain's
  /// clock may be off, so ages are never measured against it.
  final DateTime receivedAt;

  final TripLink link;
  final bool hasArrived;

  TripSnapshotEntity withLink(TripLink link) => TripSnapshotEntity(
    distanceAlong: distanceAlong,
    progress: progress,
    receivedAt: receivedAt,
    link: link,
    hasArrived: hasArrived,
  );

  @override
  List<Object?> get props => [
    distanceAlong,
    progress,
    receivedAt,
    link,
    hasArrived,
  ];
}
