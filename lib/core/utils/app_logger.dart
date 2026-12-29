import 'dart:developer' as developer;

/// The only logging entry point. Never pass keys or a real person's location.
abstract final class AppLogger {
  static void debug(String message, {String name = 'app'}) {
    developer.log(message, name: name, level: 500);
  }

  static void warning(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String name = 'app',
  }) {
    developer.log(
      message,
      name: name,
      level: 900,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String name = 'app',
  }) {
    developer.log(
      message,
      name: name,
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
