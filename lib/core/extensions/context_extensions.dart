import 'package:material_ui/material_ui.dart';

import '../resources/tokens/app_tokens.dart';

extension ContextExtensions on BuildContext {
  /// Colours, spacing, sizes, text styles and durations of the design.
  AppTokens get tokens =>
      Theme.of(this).extension<AppTokens>() ?? const AppTokens();

  /// [duration], or none for a rider who asked the phone for less motion.
  Duration motion(Duration duration) =>
      MediaQuery.disableAnimationsOf(this) ? Duration.zero : duration;
}
