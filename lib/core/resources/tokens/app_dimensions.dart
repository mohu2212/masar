/// Distances between and inside elements.
class AppSpacing {
  const AppSpacing();

  final xxs = 2.0;
  final xs = 4.0;
  final sm = 8.0;
  final md = 12.0;
  final lg = 16.0;
  final xl = 20.0;

  /// From the card to the bottom of the screen.
  final cardBottom = 34.0;

  /// From the edge of the ticket, or from its perforation, to what is printed
  /// on it.
  final ticketEdge = 18.0;

  /// Between the two parts of a torn ticket.
  final ticketTear = 8.0;

  /// From the status bar to a message at the top.
  final messageTop = 12.0;

  /// Room the map keeps free under the status bar, for messages and buttons.
  final mapTop = 56.0;

  /// Room under the map buttons for the Google logo, which must stay visible.
  final mapLogo = 32.0;
}

class AppRadii {
  const AppRadii();

  final bar = 4.0;
  final plate = 5.0;
  final notch = 8.0;
  final strip = 12.0;
  final control = 14.0;
  final toast = 16.0;
  final card = 24.0;
}

/// Sizes the design fixes. Where one of them holds text it is a minimum, so
/// larger text can still grow.
class AppSizes {
  const AppSizes();

  final button = 52.0;
  final spinner = 20.0;
  final spinnerStroke = 2.5;
  final mapButton = 48.0;
  final mapButtonIcon = 24.0;
  final smallIcon = 20.0;
  final hairline = 1.0;
  final captainRow = 52.0;
  final captainRowWide = 300.0;
  final avatar = 44.0;
  final ratingStar = 12.0;
  final strip = 40.0;
  final toast = 68.0;
  final toastBadge = 32.0;
  final toastIcon = 18.0;
  final statusScrim = 96.0;

  // The card stays a card on wide screens, and never hides the whole map.
  final cardMaxWidth = 460.0;
  final cardMaxHeightFactor = 0.62;

  // Ticket
  final perforation = 1.5;
  final perforationDash = 4.0;
  final arrivedStamp = 58.0;

  /// The numbers at the normal text size: a label over the big one.
  final metrics = 68.0;

  /// The least room for both numbers in one row, at the normal text size.
  final metricsRow = 150.0;
  final pendingTime = 84.0;
  final pendingTimeHeight = 36.0;
  final pendingDistance = 56.0;
  final pendingDistanceHeight = 22.0;

  // The road on the ticket
  final scene = 52.0;

  /// From the top of the scene to the middle of the road.
  final sceneGround = 46.0;
  final roadWidth = 2.5;
  final roadStart = 10.0;

  /// From the beginning of one dash to the beginning of the next.
  final roadStep = 11.0;
  final roadDash = 6.0;
  final roadBreak = 28.0;
  final roadCross = 8.0;
  final tripCarWidth = 30.0;
  final tripCarHeight = 14.2;
  final tripPinWidth = 15.0;
  final tripPinHeight = 22.0;

  // Map
  final pinHeight = 50.0;
  final pinTip = 49.0;
  final pinLift = 10.0;
  final pinShadowWidth = 10.0;
  final pinShadowHeight = 4.0;
  final routePinHeight = 40.0;
  final pickupMarker = 20.0;
  final pickupMarkerBorder = 4.0;
  final routeEndMarker = 12.0;
  final routeEndMarkerBorder = 3.0;
  final carMarker = 44.0;
  final carIcon = 34.0;

  /// Transparent edge around a drawn marker, for its shadow.
  final markerMargin = 10.0;
  final routeWidth = 6;
  final routeCasingWidth = 10;

  // Saudi plate
  final plateWidth = 104.0;
  final plateHeight = 52.0;
  final plateBorder = 1.5;
  final plateDigits = 46.0;
  final plateStrip = 16.0;
  final plateLetter = 12.5;
  final plateDot = 8.0;
}

class AppDurations {
  const AppDurations();

  final cardSwitch = const Duration(milliseconds: 280);
  final message = const Duration(milliseconds: 240);
  final pinLift = const Duration(milliseconds: 160);
  final progress = const Duration(milliseconds: 900);

  /// One dash of the road takes the place of the next.
  final roadStep = const Duration(milliseconds: 500);
  final ticketTear = const Duration(milliseconds: 700);
  final toastVisible = const Duration(seconds: 3);
}
