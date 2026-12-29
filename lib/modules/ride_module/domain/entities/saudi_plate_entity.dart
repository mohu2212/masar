import 'package:equatable/equatable.dart';

/// The 17 letters used on Saudi plates, each with its fixed Latin partner.
enum PlateLetter {
  alef('أ', 'A'),
  ba('ب', 'B'),
  hah('ح', 'J'),
  dal('د', 'D'),
  ra('ر', 'R'),
  seen('س', 'S'),
  sad('ص', 'X'),
  tah('ط', 'T'),
  ain('ع', 'E'),
  qaf('ق', 'G'),
  kaf('ك', 'K'),
  lam('ل', 'L'),
  meem('م', 'Z'),
  noon('ن', 'N'),
  heh('هـ', 'H'),
  waw('و', 'U'),
  yeh('ى', 'V');

  const PlateLetter(this.arabic, this.latin);

  final String arabic;
  final String latin;
}

/// A private Saudi plate: three letters and up to four digits.
class SaudiPlateEntity extends Equatable {
  const SaudiPlateEntity({required this.letters, required this.digits});

  /// In reading order, first letter first.
  final List<PlateLetter> letters;

  /// Western digits, as `1234`.
  final String digits;

  @override
  List<Object?> get props => [letters, digits];
}
