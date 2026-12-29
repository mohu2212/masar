import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Which Firebase project the app talks to.
///
/// These values name the project, they do not open it: what each user may
/// read and write is decided by `database.rules.json`.
abstract final class DefaultFirebaseOptions {
  static const _projectId = 'masar-52fc7';
  static const _senderId = '987425740865';
  static const _databaseUrl =
      'https://masar-52fc7-default-rtdb.europe-west1.firebasedatabase.app';

  static const _android = FirebaseOptions(
    apiKey: 'AIzaSyCIwgzJWNQBSrzVs_Wojnnntg8iIdqva00',
    appId: '1:987425740865:android:f057a0d53c6318bb274ec0',
    messagingSenderId: _senderId,
    projectId: _projectId,
    databaseURL: _databaseUrl,
  );

  static const _ios = FirebaseOptions(
    apiKey: 'AIzaSyDNURf18Enja44XC-p6xtogOfP5jCjfnvU',
    appId: '1:987425740865:ios:c5b1b4be26d288d5274ec0',
    messagingSenderId: _senderId,
    projectId: _projectId,
    databaseURL: _databaseUrl,
    iosBundleId: 'com.masar.app',
  );

  static FirebaseOptions get currentPlatform => switch (defaultTargetPlatform) {
    TargetPlatform.android => _android,
    TargetPlatform.iOS => _ios,
    _ => throw UnsupportedError('Masar runs on Android and iOS only'),
  };
}
