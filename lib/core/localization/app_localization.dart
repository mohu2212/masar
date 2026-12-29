import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../constants/app_assets.dart';

/// Gives the app its texts. Arabic is the only language.
class AppLocalization extends StatelessWidget {
  const AppLocalization({required this.child, super.key});

  static const _arabic = Locale('ar');

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return EasyLocalization(
      supportedLocales: const [_arabic],
      startLocale: _arabic,
      path: AppAssets.translations,
      useOnlyLangCode: true,
      saveLocale: false,
      // By default the package knows only zero, one, two and other. Arabic
      // also needs few and many: 3 دقائق, but 11 دقيقة.
      ignorePluralRules: false,
      child: child,
    );
  }

  /// For `MaterialApp`. The package's own list still carries the Material
  /// texts of the old library, which `material_ui` widgets do not read.
  static List<LocalizationsDelegate<Object?>> delegatesOf(
    BuildContext context,
  ) {
    return [
      ?EasyLocalization.of(context)?.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ];
  }
}
