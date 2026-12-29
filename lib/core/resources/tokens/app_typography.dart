import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Text styles. One variable font covers Arabic, Latin and digits.
class AppTypography {
  const AppTypography(this._colors);

  static const fontFamily = 'Alexandria';

  final AppColors _colors;

  // On the ticket
  TextStyle get title =>
      _style(22, FontWeight.w700, _colors.onTicket, height: 32);
  TextStyle get helper =>
      _style(14, FontWeight.w400, _colors.onTicketMuted, height: 22);
  TextStyle get helperError =>
      _style(14, FontWeight.w600, _colors.onTicket, height: 22);
  TextStyle get metricLabel =>
      _style(13, FontWeight.w400, _colors.onTicketMuted, height: 20);

  // The two numbers stand on one line because of these heights.
  TextStyle get time =>
      _style(56, FontWeight.w700, _colors.onTicket, height: 48);
  TextStyle get timeUnit =>
      _style(18, FontWeight.w600, _colors.onTicket, height: 20);
  TextStyle get distance =>
      _style(26, FontWeight.w600, _colors.onTicket, height: 26);
  TextStyle get distanceUnit =>
      _style(14, FontWeight.w500, _colors.onTicket, height: 16);
  TextStyle get place =>
      _style(13, FontWeight.w600, _colors.onTicket, height: 20);
  TextStyle get placeDetail =>
      _style(13, FontWeight.w400, _colors.onTicketMuted, height: 20);

  // On white
  TextStyle get button =>
      _style(16, FontWeight.w600, _colors.onPrimary, height: 24);
  TextStyle get note =>
      _style(14, FontWeight.w400, _colors.textSecondary, height: 22);
  TextStyle get fact => _style(14, FontWeight.w600, _colors.ink, height: 22);
  TextStyle get detail => _style(12, FontWeight.w500, _colors.textSecondary);
  TextStyle get captainName => _style(16, FontWeight.w600, _colors.ink);
  TextStyle get captainInitial => _style(16, FontWeight.w600, _colors.ticket);
  TextStyle get rating => _style(12, FontWeight.w600, _colors.ink);

  // On the map
  TextStyle get warning => _style(14, FontWeight.w600, _colors.onWarning);

  TextStyle get plateDigits => _style(15, FontWeight.w700, _colors.ink);
  TextStyle get plateArabic => _style(13, FontWeight.w700, _colors.ink);
  TextStyle get plateLatin => _style(12, FontWeight.w700, _colors.ink);
  TextStyle get plateCountry =>
      _style(8, FontWeight.w700, _colors.ink, height: 10);

  static TextStyle _style(
    double size,
    FontWeight weight,
    Color color, {
    double? height,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height == null ? null : height / size,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }
}
