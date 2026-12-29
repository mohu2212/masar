import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_translation_keys.dart';
import 'core/localization/app_localization.dart';
import 'core/resources/app_theme.dart';
import 'core/services/services_locator.dart';
import 'modules/ride_module/presentation/controllers/ride_plan/ride_plan_bloc.dart';
import 'modules/ride_module/presentation/controllers/ride_tracking/ride_tracking_bloc.dart';
import 'modules/ride_module/presentation/screens/ride_screen.dart';

/// The app under [AppLocalization]: one theme, one language, one screen.
class MasarApp extends StatelessWidget {
  const MasarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => context.tr(AppTranslationKeys.appName),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: AppLocalization.delegatesOf(context),
      home: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => sl<RidePlanBloc>()),
          BlocProvider(create: (_) => sl<RideTrackingBloc>()),
        ],
        child: const RideScreen(),
      ),
    );
  }
}
