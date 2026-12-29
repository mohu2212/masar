import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/constants/app_translation_keys.dart';
import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../domain/entities/saudi_plate_entity.dart';

/// A private Saudi number plate.
///
/// Digits on the left and letters on the right, Arabic above Latin, and each
/// Latin letter under its Arabic one. It is a picture of a real object, so it
/// is laid out left to right in every language and does not grow with the
/// text size.
class SaudiPlate extends StatelessWidget {
  const SaudiPlate(this.plate, {super.key});

  final SaudiPlateEntity plate;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final line = BorderSide(
      color: tokens.colors.ink,
      width: tokens.sizes.hairline,
    );
    return Semantics(
      label: context.tr(
        AppTranslationKeys.plateLabel,
        namedArgs: {
          'letters': plate.letters.map((letter) => letter.arabic).join(' '),
          'digits': plate.digits,
        },
      ),
      excludeSemantics: true,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery.withNoTextScaling(
          child: Container(
            width: tokens.sizes.plateWidth,
            height: tokens.sizes.plateHeight,
            decoration: BoxDecoration(
              color: tokens.colors.surface,
              borderRadius: BorderRadius.circular(tokens.radii.plate),
            ),
            // In front, so the inner lines end under the frame.
            foregroundDecoration: BoxDecoration(
              border: Border.all(
                color: tokens.colors.ink,
                width: tokens.sizes.plateBorder,
              ),
              borderRadius: BorderRadius.circular(tokens.radii.plate),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border(bottom: line),
                          ),
                          child: _PlateRow(
                            digits: _toArabicDigits(plate.digits),
                            letters: _letters((letter) => letter.arabic),
                            letterStyle: tokens.text.plateArabic,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _PlateRow(
                          digits: plate.digits,
                          letters: _letters((letter) => letter.latin),
                          letterStyle: tokens.text.plateLatin,
                        ),
                      ),
                    ],
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(border: Border(left: line)),
                  child: const _CountryStrip(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Arabic is read from the right, so the first letter goes last.
  List<String> _letters(String Function(PlateLetter letter) script) =>
      plate.letters.reversed.map(script).toList();

  static String _toArabicDigits(String digits) {
    const arabicZero = 0x0660;
    const westernZero = 0x0030;
    return String.fromCharCodes(
      digits.codeUnits.map((unit) => unit - westernZero + arabicZero),
    );
  }
}

/// One script: the digits, a line, then the letters in equal cells.
class _PlateRow extends StatelessWidget {
  const _PlateRow({
    required this.digits,
    required this.letters,
    required this.letterStyle,
  });

  final String digits;
  final List<String> letters;
  final TextStyle letterStyle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: tokens.sizes.plateDigits,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              right: BorderSide(
                color: tokens.colors.ink,
                width: tokens.sizes.hairline,
              ),
            ),
          ),
          child: Text(digits, style: tokens.text.plateDigits),
        ),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final letter in letters)
                SizedBox(
                  width: tokens.sizes.plateLetter,
                  child: Text(
                    letter,
                    style: letterStyle,
                    textAlign: TextAlign.center,
                    softWrap: false,
                    overflow: TextOverflow.visible,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// K S A and the round mark on the right edge. The emblem of the real plate is
/// left out: it is not allowed in commercial work.
class _CountryStrip extends StatelessWidget {
  const _CountryStrip();

  static const _letters = ['K', 'S', 'A'];

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SizedBox(
      width: tokens.sizes.plateStrip,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final letter in _letters)
            Text(letter, style: tokens.text.plateCountry),
          SizedBox(height: tokens.space.xxs),
          Container(
            width: tokens.sizes.plateDot,
            height: tokens.sizes.plateDot,
            decoration: BoxDecoration(
              color: tokens.colors.ink,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}
