import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/constants/app_assets.dart';
import '../../../../../../core/constants/app_translation_keys.dart';
import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/widgets/app_icon.dart';

/// Good news for a few seconds: the captain is back on the map.
class RestoredLinkToast extends StatelessWidget {
  const RestoredLinkToast({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        constraints: BoxConstraints(minHeight: tokens.sizes.toast),
        padding: EdgeInsets.all(tokens.space.md),
        decoration: BoxDecoration(
          color: tokens.colors.surface,
          borderRadius: BorderRadius.circular(tokens.radii.toast),
          boxShadow: tokens.cardShadow,
        ),
        child: Row(
          spacing: tokens.space.xl,
          children: [
            Container(
              width: tokens.sizes.toastBadge,
              height: tokens.sizes.toastBadge,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tokens.colors.primary,
                shape: BoxShape.circle,
              ),
              child: AppIcon(
                AppAssets.checkIcon,
                size: tokens.sizes.toastIcon,
                color: tokens.colors.onPrimary,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: tokens.space.xxs,
                children: [
                  Text(
                    context.tr(AppTranslationKeys.backTitle),
                    style: tokens.text.fact,
                  ),
                  Text(
                    context.tr(AppTranslationKeys.backHelper),
                    style: tokens.text.detail,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
