import 'dart:async';

import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/captain_update_entity.dart';

/// Sends one report at a time and remembers only the newest one waiting.
///
/// While the phone is offline a write does not finish. Queueing every report
/// would replay the whole outage on return, one stale position after another.
class NewestUpdateSender {
  NewestUpdateSender(this._send);

  final Future<void> Function(CaptainUpdateEntity update) _send;

  CaptainUpdateEntity? _waiting;
  bool _isSending = false;

  void add(CaptainUpdateEntity update) {
    _waiting = update;
    if (!_isSending) unawaited(_sendWaiting());
  }

  /// Drops the report that has not been sent yet.
  void clear() => _waiting = null;

  Future<void> _sendWaiting() async {
    _isSending = true;
    for (var update = _waiting; update != null; update = _waiting) {
      _waiting = null;
      try {
        await _send(update);
      } catch (error, stackTrace) {
        // The next report replaces this one in a second.
        AppLogger.warning(
          'A captain report was not sent',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
    _isSending = false;
  }
}
