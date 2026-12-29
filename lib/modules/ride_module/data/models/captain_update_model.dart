import '../../../../core/geo/geo_point.dart';
import '../../domain/entities/captain_update_entity.dart';

/// A captain's report as it is stored in the live feed.
class CaptainUpdateModel {
  const CaptainUpdateModel({
    required this.sessionId,
    required this.sequence,
    required this.latitude,
    required this.longitude,
    required this.heading,
    required this.capturedAt,
    required this.status,
  });

  factory CaptainUpdateModel.fromEntity(CaptainUpdateEntity update) {
    return CaptainUpdateModel(
      sessionId: update.sessionId,
      sequence: update.sequence,
      latitude: update.position.latitude,
      longitude: update.position.longitude,
      heading: update.heading,
      capturedAt: update.capturedAt.millisecondsSinceEpoch,
      status: update.status.name,
    );
  }

  factory CaptainUpdateModel.fromMap(Map<Object?, Object?> map) {
    return CaptainUpdateModel(
      sessionId: map['sessionId']! as String,
      sequence: (map['sequence']! as num).toInt(),
      latitude: (map['latitude']! as num).toDouble(),
      longitude: (map['longitude']! as num).toDouble(),
      heading: (map['heading']! as num).toDouble(),
      capturedAt: (map['capturedAt']! as num).toInt(),
      status: map['status']! as String,
    );
  }

  final String sessionId;
  final int sequence;
  final double latitude;
  final double longitude;
  final double heading;

  /// Milliseconds since the epoch.
  final int capturedAt;
  final String status;

  Map<String, Object> toMap() => {
    'sessionId': sessionId,
    'sequence': sequence,
    'latitude': latitude,
    'longitude': longitude,
    'heading': heading,
    'capturedAt': capturedAt,
    'status': status,
  };

  CaptainUpdateEntity toEntity() => CaptainUpdateEntity(
    sessionId: sessionId,
    sequence: sequence,
    position: GeoPoint(latitude: latitude, longitude: longitude),
    heading: heading,
    capturedAt: DateTime.fromMillisecondsSinceEpoch(capturedAt),
    status: TripStatus.values.byName(status),
  );
}
