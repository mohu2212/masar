import 'dart:async';
import 'dart:math' as math;

import 'package:either_dart/either.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/base_usecase.dart';
import '../entities/captain_update_entity.dart';
import '../entities/trip_entity.dart';
import '../entities/trip_link_policy.dart';
import '../entities/trip_snapshot_entity.dart';
import '../repository/base_trip_repository.dart';

/// Follows a running trip and decides whether its connection is alive.
///
/// Emits a snapshot for every accepted update, and one more when the link is
/// lost. Ends when the captain reports the arrival.
class WatchTrip extends BaseStreamUseCase<TripSnapshotEntity, TripEntity> {
  const WatchTrip(
    this._repository, {
    this._now = DateTime.now,
    this._policy = const TripLinkPolicy(),
  });

  final BaseTripRepository _repository;
  final DateTime Function() _now;
  final TripLinkPolicy _policy;

  @override
  Stream<Either<Failure, TripSnapshotEntity>> call(TripEntity trip) {
    return _TripWatch(
      trip: trip,
      repository: _repository,
      policy: _policy,
      now: _now,
    ).snapshots;
  }
}

/// The state of one [WatchTrip] subscription.
class _TripWatch {
  _TripWatch({
    required this.trip,
    required this.repository,
    required this.policy,
    required this.now,
  });

  final TripEntity trip;
  final BaseTripRepository repository;
  final TripLinkPolicy policy;
  final DateTime Function() now;

  late final _output = StreamController<Either<Failure, TripSnapshotEntity>>(
    onListen: _start,
    onCancel: _stop,
  );

  Stream<Either<Failure, TripSnapshotEntity>> get snapshots => _output.stream;

  StreamSubscription<Either<Failure, CaptainUpdateEntity>>? _updates;
  StreamSubscription<Either<Failure, bool>>? _connection;
  Timer? _heartbeat;

  TripSnapshotEntity? _last;
  int _lastSequence = -1;
  int _retries = 0;
  late DateTime _lastBeat;
  late DateTime _quietSince;
  late DateTime _nextRetry;

  void _start() {
    _lastBeat = _quietSince = _nextRetry = now();
    _updates = repository
        .watchUpdates(trip)
        .listen((result) => result.fold(_onFeedError, _onUpdate));
    _connection = repository.watchConnection().listen(
      (result) => result.fold(_onFeedError, _onConnection),
    );
    _heartbeat = Timer.periodic(policy.heartbeat, (_) => _onHeartbeat());
  }

  /// Does not wait for the feed to confirm: the end of a trip must not depend
  /// on the network answering once more.
  void _stop() {
    _heartbeat?.cancel();
    unawaited(_updates?.cancel());
    unawaited(_connection?.cancel());
  }

  void _onUpdate(CaptainUpdateEntity update) {
    if (update.sessionId != trip.sessionId) return;
    if (update.sequence <= _lastSequence) return;
    _lastSequence = update.sequence;
    _quietSince = now();

    final path = trip.route.path;
    final hasArrived = update.status == TripStatus.arrived;
    final distanceAlong = hasArrived
        ? path.length
        : path.project(update.position, from: _last?.distanceAlong ?? 0);
    _emit(
      TripSnapshotEntity(
        distanceAlong: distanceAlong,
        progress: trip.route.progressAt(distanceAlong),
        receivedAt: _quietSince,
        hasArrived: hasArrived,
      ),
    );
    if (hasArrived) _finish();
  }

  /// Being connected is not proof that the captain is: only a newer update
  /// brings the link back. Being disconnected is proof of the opposite.
  void _onConnection(bool isConnected) {
    if (!isConnected) _markLost();
  }

  void _onFeedError(Failure failure) {
    if (_last == null) {
      _fail(failure);
    } else {
      _markLost();
    }
  }

  void _onHeartbeat() {
    final time = now();
    final wasSuspended = time.difference(_lastBeat) > policy.suspendedAfter;
    _lastBeat = time;
    if (wasSuspended) {
      _quietSince = _nextRetry = time;
      return;
    }

    final silence = time.difference(_quietSince);
    switch (_last?.link) {
      case null:
        if (silence >= policy.firstUpdateLimit) _fail(const NoAnswerFailure());
      case TripLink.live:
        if (silence >= policy.silenceLimit) _markLost();
      case TripLink.lost:
        if (!time.isBefore(_nextRetry)) _retry(time);
    }
  }

  void _markLost() {
    final last = _last;
    // Before the first update there is nothing to lose: the connection simply
    // has not opened yet.
    if (last == null || last.link == TripLink.lost) return;
    _retries = 0;
    _nextRetry = now().add(policy.retryDelays.first);
    _emit(last.withLink(TripLink.lost));
  }

  void _retry(DateTime time) {
    _retries = math.min(_retries + 1, policy.retryDelays.length - 1);
    _nextRetry = time.add(policy.retryDelays[_retries]);
    // The result is not needed: the trip stays lost until an update arrives.
    unawaited(repository.reconnect());
  }

  void _emit(TripSnapshotEntity snapshot) {
    _last = snapshot;
    if (!_output.isClosed) _output.add(Right(snapshot));
  }

  void _fail(Failure failure) {
    if (!_output.isClosed) _output.add(Left(failure));
    _finish();
  }

  void _finish() {
    _stop();
    unawaited(_output.close());
  }
}
