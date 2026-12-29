import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/config/app_config.dart';
import '../../../../../core/constants/app_assets.dart';
import '../../../../../core/constants/app_translation_keys.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/widgets/round_icon_button.dart';
import '../../controllers/ride_tracking/ride_tracking_bloc.dart';

/// The buttons over the map while the car is on the road.
class TripControls extends StatelessWidget {
  const TripControls({
    required this.isLost,
    required this.onRecenter,
    this.showDemo = AppConfig.showDemoControls,
    super.key,
  });

  final bool isLost;
  final VoidCallback onRecenter;

  /// Adds the button that cuts the connection, for showing what happens then.
  final bool showDemo;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.space.sm,
      children: [
        if (showDemo)
          RoundIconButton(
            icon: AppAssets.wifiOffIcon,
            iconSize: tokens.sizes.smallIcon,
            color: tokens.colors.warning,
            label: context.tr(
              isLost
                  ? AppTranslationKeys.restoreConnectionLabel
                  : AppTranslationKeys.cutConnectionLabel,
            ),
            onPressed: () =>
                context.read<RideTrackingBloc>().add(const ToggleOutageEvent()),
          ),
        RoundIconButton(
          icon: AppAssets.locateIcon,
          label: context.tr(AppTranslationKeys.recenterLabel),
          onPressed: onRecenter,
        ),
      ],
    );
  }
}
