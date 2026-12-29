import 'dart:async';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/localization/app_localization.dart';
import 'core/services/error_handlers.dart';
import 'core/services/services_locator.dart';

/// Everything that has to be ready before the first frame. Whatever can wait
/// starts after it.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorHandlers.register();
  setUpServices();
  await EasyLocalization.ensureInitialized();
  runApp(const AppLocalization(child: MasarApp()));
  unawaited(prepareLiveFeed());
}
