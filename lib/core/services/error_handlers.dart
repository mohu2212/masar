import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../utils/app_logger.dart';

/// Catches what no other code did, so a bug is logged instead of lost.
abstract final class ErrorHandlers {
  static void register() {
    // Errors while building, painting or handling a gesture.
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      AppLogger.error(
        'Flutter error',
        error: details.exception,
        stackTrace: details.stack,
      );
    };

    // Everything else, such as a Future nobody waited for.
    PlatformDispatcher.instance.onError = (error, stackTrace) {
      AppLogger.error('Uncaught error', error: error, stackTrace: stackTrace);
      return true;
    };

    // A broken widget leaves a gap, not a grey box over the map.
    if (kReleaseMode) ErrorWidget.builder = (_) => const SizedBox.shrink();
  }
}
