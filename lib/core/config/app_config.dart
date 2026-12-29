/// Where the captain's position comes from.
enum TrackingSource {
  /// Firebase Realtime Database: rider and captain are two real connections.
  firebase,

  /// The same trip in memory, for running the app without a backend.
  local,
}

/// Build-time settings, passed with `--dart-define`.
///
/// Google Maps keys are not here: the map SDKs read them from the native
/// projects, which Dart values never reach.
abstract final class AppConfig {
  static const routingBaseUrl = String.fromEnvironment(
    'ROUTING_BASE_URL',
    defaultValue: 'https://router.project-osrm.org/',
  );

  /// Shows the button that cuts and restores the connection.
  ///
  /// A flag rather than `kDebugMode`, because reviewers run a release build.
  static const showDemoControls = bool.fromEnvironment(
    'SHOW_DEMO_CONTROLS',
    defaultValue: true,
  );

  /// The public OSRM server asks every app to name itself.
  static const userAgent = 'Masar/1.0';

  static const _trackingSource = String.fromEnvironment(
    'TRACKING_SOURCE',
    defaultValue: 'firebase',
  );

  static TrackingSource get trackingSource =>
      TrackingSource.values.asNameMap()[_trackingSource] ??
      TrackingSource.firebase;
}
