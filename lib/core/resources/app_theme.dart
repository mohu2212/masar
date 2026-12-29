import 'package:material_ui/material_ui.dart';

import 'tokens/app_tokens.dart';
import 'tokens/app_typography.dart';

abstract final class AppTheme {
  static ThemeData get light {
    const tokens = AppTokens();
    final colors = tokens.colors;
    return ThemeData(
      fontFamily: AppTypography.fontFamily,
      scaffoldBackgroundColor: colors.background,
      colorScheme: ColorScheme.light(
        primary: colors.primary,
        onPrimary: colors.onPrimary,
        secondary: colors.ink,
        surface: colors.surface,
        onSurface: colors.ink,
        error: colors.error,
        outlineVariant: colors.border,
      ),
      extensions: const [tokens],
    );
  }
}
