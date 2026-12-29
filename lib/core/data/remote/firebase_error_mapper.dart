import 'dart:async';

import 'package:firebase_core/firebase_core.dart';

import '../../constants/app_translation_keys.dart';
import '../../errors/app_message.dart';
import '../../errors/exceptions.dart';
import '../../utils/app_logger.dart';

/// Turns Firebase errors into an [AppException].
abstract final class FirebaseErrorMapper {
  /// A database write does not fail while the phone is offline, it waits.
  /// Whatever the rider is waiting for has to give up by itself.
  static const _answerTime = Duration(seconds: 10);

  /// Runs an operation somebody is waiting for.
  static Future<T> guard<T>(Future<T> Function() operation) async {
    try {
      return await operation().timeout(_answerTime);
    } on FirebaseException catch (error) {
      throw map(error);
    } on TimeoutException {
      throw const NetworkException(AppMessage(AppTranslationKeys.errorTimeout));
    }
  }

  static AppException map(FirebaseException error) {
    switch (error.code) {
      case 'network-request-failed' ||
          'network-error' ||
          'disconnected' ||
          'unavailable':
        return const NetworkException();
      case 'too-many-requests':
        return const ServerException(AppMessage(AppTranslationKeys.errorBusy));
      default:
        // Rejected by the rules, or a setting of the project. The rider can
        // only try again, but the cause must not get lost.
        AppLogger.error('Firebase refused: ${error.code}', error: error);
        return const ServerException(
          AppMessage(AppTranslationKeys.errorTripUnavailable),
        );
    }
  }
}
