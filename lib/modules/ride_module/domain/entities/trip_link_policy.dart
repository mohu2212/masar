/// How patient the rider's phone is with a silent captain.
class TripLinkPolicy {
  const TripLinkPolicy({
    this.silenceLimit = const Duration(seconds: 5),
    this.firstUpdateLimit = const Duration(seconds: 10),
    this.retryDelays = const [
      Duration(seconds: 8),
      Duration(seconds: 16),
      Duration(seconds: 30),
    ],
    this.heartbeat = const Duration(milliseconds: 500),
    this.suspendedAfter = const Duration(seconds: 3),
  });

  /// Silence that counts as a lost connection. Updates come every second, so
  /// this is five in a row.
  final Duration silenceLimit;

  /// How long to wait for the very first update before giving up.
  final Duration firstUpdateLimit;

  /// Waits before each automatic reconnection. The last one repeats.
  final List<Duration> retryDelays;

  /// How often the silence is measured.
  final Duration heartbeat;

  /// A longer gap between two heartbeats means the phone suspended the app,
  /// which says nothing about the captain.
  final Duration suspendedAfter;
}
