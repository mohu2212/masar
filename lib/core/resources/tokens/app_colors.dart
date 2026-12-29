import 'dart:ui';

/// The palette. The design is light only and fixed, so there is no seed colour
/// and no dark variant.
class AppColors {
  const AppColors();

  final ink = const Color(0xFF123C32);
  final primary = const Color(0xFF087F5B);
  final primaryDisabled = const Color(0xFF9CCABB);
  final onPrimary = const Color(0xFFFFFFFF);
  final background = const Color(0xFFF7F8F5);
  final surface = const Color(0xFFFFFFFF);
  final textSecondary = const Color(0xFF64716B);
  final border = const Color(0xFFE5EAE6);
  final warning = const Color(0xFFD97706);
  final onWarning = const Color(0xFF0B1F1A);
  final error = const Color(0xFFB42318);

  // The ticket. What is printed on it is white, more or less see-through, so
  // it suits the green of a live trip and the grey of a lost one.
  final ticket = const Color(0xFF0B5A44);
  final ticketLost = const Color(0xFF3F4A46);
  final onTicket = const Color(0xFFFFFFFF);
  final onTicketMuted = const Color(0xCCFFFFFF);
  final onTicketPending = const Color(0x29FFFFFF);
  final perforation = const Color(0xFFC9D3CD);
  final avatar = const Color(0xFFE6F2EC);

  /// The driven road and the arrival stamp. For drawings, never for text.
  final sand = const Color(0xFFF3D19C);
  final roadAhead = const Color(0x8CFFFFFF);
  final roadOpen = const Color(0x59FFFFFF);
  final roadLost = const Color(0xD9FFFFFF);
  final roadLostAhead = const Color(0x73FFFFFF);
  final tripCarLost = const Color(0xFFB2B7B5);

  final routeTravelled = const Color(0xFFA9BDB4);
  final routeCasing = const Color(0xFFFFFFFF);

  final cardShadow = const Color(0x1A123C32);
  final markerShadow = const Color(0x38123C32);
  final statusBar = const Color(0x00000000);
  final statusScrim = const Color(0xE6F7F8F5);
  final statusScrimEnd = const Color(0x00F7F8F5);
}
