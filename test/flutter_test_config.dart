import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the font of the app before every test file, so a text is as wide in
/// a test as it is on a phone.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final font = FontLoader('Alexandria')
    ..addFont(rootBundle.load('assets/fonts/Alexandria.ttf'));
  await font.load();
  await testMain();
}
