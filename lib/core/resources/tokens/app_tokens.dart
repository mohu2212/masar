import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_dimensions.dart';
import 'app_typography.dart';

/// Every visual value in the app. Widgets read it as `context.tokens`.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens();

  static const _colors = AppColors();

  AppColors get colors => _colors;
  AppTypography get text => const AppTypography(_colors);
  AppSpacing get space => const AppSpacing();
  AppRadii get radii => const AppRadii();
  AppSizes get sizes => const AppSizes();
  AppDurations get durations => const AppDurations();

  List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: colors.cardShadow,
      offset: const Offset(0, 4),
      blurRadius: 24,
    ),
  ];

  List<BoxShadow> get controlShadow => [
    BoxShadow(
      color: colors.markerShadow,
      offset: const Offset(0, 2),
      blurRadius: 8,
    ),
  ];

  // One fixed theme: there is nothing to copy with or to animate towards.
  @override
  AppTokens copyWith() => this;

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) => this;
}
