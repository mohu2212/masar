import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/constants/app_translation_keys.dart';
import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../domain/entities/captain_entity.dart';
import 'saudi_plate.dart';

/// Who is driving, and which car to look for.
class CaptainRow extends StatelessWidget {
  const CaptainRow(this.captain, {super.key});

  final CaptainEntity captain;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: tokens.sizes.captainRow),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            // On a narrow phone the name and the plate need its place.
            if (constraints.maxWidth >= tokens.sizes.captainRowWide) ...[
              _Avatar(captain.name),
              SizedBox(width: tokens.space.md),
            ],
            Expanded(child: _CaptainDetails(captain)),
            SizedBox(width: tokens.space.sm),
            SaudiPlate(captain.plate),
          ],
        ),
      ),
    );
  }
}

class _CaptainDetails extends StatelessWidget {
  const _CaptainDetails(this.captain);

  final CaptainEntity captain;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: tokens.space.xs,
        children: [
          // Wraps under large text instead of squeezing the name.
          Wrap(
            spacing: tokens.space.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(captain.name, style: tokens.text.captainName),
              _Rating(captain.rating),
            ],
          ),
          Text(
            context.tr(
              AppTranslationKeys.carDescription,
              namedArgs: {'model': captain.carModel, 'color': captain.carColor},
            ),
            style: tokens.text.detail,
          ),
        ],
      ),
    );
  }
}

/// The first letter of the name, in the place of a photo.
class _Avatar extends StatelessWidget {
  const _Avatar(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      width: tokens.sizes.avatar,
      height: tokens.sizes.avatar,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tokens.colors.avatar,
        shape: BoxShape.circle,
      ),
      child: ExcludeSemantics(
        child: MediaQuery.withNoTextScaling(
          child: Text(name.characters.first, style: tokens.text.captainInitial),
        ),
      ),
    );
  }
}

class _Rating extends StatelessWidget {
  const _Rating(this.rating);

  final double rating;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final value = rating.toStringAsFixed(1);
    return Semantics(
      label: context.tr(
        AppTranslationKeys.ratingLabel,
        namedArgs: {'rating': value},
      ),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: tokens.space.xxs,
        children: [
          SizedBox.square(
            dimension: tokens.sizes.ratingStar,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: tokens.colors.warning,
                shape: const StarBorder(innerRadiusRatio: 0.45),
              ),
            ),
          ),
          Text(value, style: tokens.text.rating),
        ],
      ),
    );
  }
}
