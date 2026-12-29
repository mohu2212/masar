/// Every key in `assets/translations/ar.json`, grouped as in the file.
abstract final class AppTranslationKeys {
  static const appName = 'app.name';
  static const retry = 'common.retry';

  // Choosing the pickup, the destination and the route
  static const pickupTitle = 'plan.pickup_title';
  static const pickupHelper = 'plan.pickup_helper';
  static const pickupAction = 'plan.pickup_action';
  static const destinationTitle = 'plan.destination_title';
  static const destinationHelper = 'plan.destination_helper';
  static const destinationAction = 'plan.destination_action';
  static const destinationTooClose = 'plan.destination_too_close';
  static const routeReadyTitle = 'plan.ready_title';
  static const routeVia = 'plan.via';
  static const routeDuration = 'plan.duration';
  static const routeDistance = 'plan.distance';
  static const startAction = 'plan.start_action';
  static const routeLoadingTitle = 'plan.loading_title';
  static const routeLoadingHelper = 'plan.loading_helper';
  static const routeErrorTitle = 'plan.error_title';
  static const startErrorTitle = 'plan.start_error_title';

  // Places
  static const placeSearching = 'place.searching';
  static const placeNear = 'place.near';
  static const placeUnnamed = 'place.unnamed';
  static const placeAreaInCity = 'place.area_in_city';
  static const placeCity = 'place.city';

  // Live trip
  static const trackingTitle = 'tracking.title';
  static const trackingEta = 'tracking.eta';
  static const trackingRemaining = 'tracking.remaining';
  static const carDescription = 'tracking.car_description';
  static const lostTitle = 'tracking.lost_title';
  static const lostHelper = 'tracking.lost_helper';
  static const lostEta = 'tracking.last_eta';
  static const lostRemaining = 'tracking.last_remaining';
  static const lostSince = 'tracking.last_update_since';
  static const backTitle = 'tracking.back_title';
  static const backHelper = 'tracking.back_helper';

  // Arrival
  static const arrivedTitle = 'arrived.title';
  static const arrivedHelper = 'arrived.helper';
  static const arrivedAt = 'arrived.time';
  static const arrivedAction = 'arrived.action';

  // Units and time
  static const durationMinutes = 'units.duration_minutes';
  static const durationSeconds = 'units.duration_seconds';
  static const minuteUnit = 'units.minute_unit';
  static const kilometerUnit = 'units.kilometer';
  static const meterUnit = 'units.meter';
  static const measure = 'units.measure';
  static const clockAm = 'units.clock_am';
  static const clockPm = 'units.clock_pm';

  // Screen readers
  static const mapLabel = 'semantics.map';
  static const backLabel = 'semantics.back';
  static const recenterLabel = 'semantics.recenter';
  static const cutConnectionLabel = 'semantics.cut_connection';
  static const restoreConnectionLabel = 'semantics.restore_connection';
  static const plateLabel = 'semantics.plate';
  static const ratingLabel = 'semantics.rating';
  static const progressLabel = 'semantics.progress';

  // Errors
  static const errorUnknown = 'errors.unknown';
  static const errorNoInternet = 'errors.no_internet';
  static const errorTimeout = 'errors.timeout';
  static const errorRouteUnavailable = 'errors.route_unavailable';
  static const errorNoRoute = 'errors.no_route';
  static const errorBusy = 'errors.busy';
  static const errorTripUnavailable = 'errors.trip_unavailable';
}
