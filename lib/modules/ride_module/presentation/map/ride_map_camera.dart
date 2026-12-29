import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/constants/riyadh.dart';
import '../../../../core/geo/geo_math.dart';
import '../../../../core/geo/geo_point.dart';
import 'geo_point_extensions.dart';

/// Moves the map and knows where it looks.
///
/// The only owner of the [GoogleMapController]. The screen creates it before
/// the map exists, so a movement asked for too early is not lost: it becomes
/// the place the map opens on.
class RideMapCamera {
  static const _placeZoom = 16.0;
  static const _tripZoom = 15.5;

  static const _glideTime = Duration(milliseconds: 900);

  /// The map does not say when a glide ends. This is added for its delay.
  static const _glideSlack = Duration(milliseconds: 100);

  /// Free space around a route that is shown whole.
  static const _routeMargin = 48.0;

  /// Share of the way to the car that the camera covers with each pose. It
  /// eases in after a glide instead of snapping, and then trails the car by a
  /// few pixels.
  static const _followShare = 0.15;

  /// Smaller movements are rounding, not the rider.
  static const _noticeableMeters = 1.0;

  GoogleMapController? _controller;
  CameraPosition _position = CameraPosition(
    target: Riyadh.kingdomTower.toLatLng(),
    zoom: _placeZoom,
  );
  GeoPoint _restingPoint = Riyadh.kingdomTower;

  final _isMoving = ValueNotifier(false);
  Timer? _glide;

  bool _isFollowing = false;
  bool _isHeld = false;
  bool _isStepping = false;
  GeoPoint? _followed;
  GeoPoint? _car;

  /// Where the map is, or where it will open.
  CameraPosition get position => _position;

  /// The point in the middle, under the pin.
  GeoPoint get target => _position.target.toGeoPoint();

  /// True from the moment the point under the pin changes until the map rests.
  ValueListenable<bool> get isMoving => _isMoving;

  void attach(GoogleMapController controller) {
    _controller = controller;
    // It may have been asked to go elsewhere while the map was being created.
    _jump(_position);
  }

  /// The map is gone. Its controller must not be used again.
  void detach() {
    _glide?.cancel();
    _controller = null;
  }

  void dispose() {
    detach();
    _isMoving.dispose();
  }

  void onMove(CameraPosition position) {
    _position = position;
    if (distanceBetween(target, _restingPoint) > _noticeableMeters) {
      _isMoving.value = true;
    }
  }

  void onIdle() {
    _restingPoint = target;
    _isMoving.value = false;
  }

  /// Glides until [point] is under the pin. Returns false when the map has no
  /// way to go, and so will not report a movement.
  bool glideTo(GeoPoint point) {
    _isFollowing = false;
    return _glideTo(point, zoom: _placeZoom);
  }

  /// Puts [point] back under the pin after the free part of the map changed.
  void keepAt(GeoPoint point) {
    if (_isMoving.value || _isGliding) return;
    _jump(CameraPosition(target: point.toLatLng(), zoom: _position.zoom));
  }

  /// Shows all [points] at once, in the part of the map the card leaves free.
  void showAll(List<GeoPoint> points) {
    _isFollowing = false;
    _animate(
      CameraUpdate.newLatLngBounds(points.toLatLngBounds(), _routeMargin),
    );
  }

  /// Goes to the start of a trip and stays with the car from there.
  void startFollowing(GeoPoint car) {
    _car = car;
    recenter();
  }

  /// Back to the car, after the rider looked around.
  void recenter() {
    final car = _car;
    if (car == null) return;
    _isFollowing = true;
    _glideTo(car, zoom: _tripZoom);
  }

  /// The rider moved the map: the car no longer drags it back.
  void stopFollowing() => _isFollowing = false;

  /// A finger is on the map. The camera holds still under it: a step of its
  /// own would end the drag that is just beginning.
  void hold() => _isHeld = true;

  /// The finger is gone. The way back to the car starts where the map is now.
  void release() {
    _isHeld = false;
    _followed = null;
  }

  /// Called with every new position of the car.
  void follow(GeoPoint car) {
    _car = car;
    final controller = _controller;
    if (!_isFollowing || _isHeld || _isGliding || controller == null) return;
    // One step at a time: a slow phone skips steps instead of queueing them.
    if (_isStepping) return;
    final next = pointBetween(_followed ?? target, car, _followShare);
    _followed = next;
    _isStepping = true;
    unawaited(
      controller
          .moveCamera(CameraUpdate.newLatLng(next.toLatLng()))
          .whenComplete(() => _isStepping = false),
    );
  }

  bool get _isGliding => _glide?.isActive ?? false;

  bool _glideTo(GeoPoint point, {required double zoom}) {
    final isAlreadyThere = distanceBetween(target, point) < _noticeableMeters;
    if (_controller == null || (isAlreadyThere && _position.zoom == zoom)) {
      _restingPoint = point;
      _position = CameraPosition(target: point.toLatLng(), zoom: zoom);
      return false;
    }
    _animate(CameraUpdate.newLatLngZoom(point.toLatLng(), zoom));
    return !isAlreadyThere;
  }

  void _animate(CameraUpdate update) {
    final controller = _controller;
    if (controller == null) return;
    _followed = null;
    _glide?.cancel();
    _glide = Timer(_glideTime + _glideSlack, () {});
    unawaited(controller.animateCamera(update, duration: _glideTime));
  }

  void _jump(CameraPosition position) {
    _position = position;
    _restingPoint = target;
    unawaited(
      _controller?.moveCamera(CameraUpdate.newCameraPosition(position)),
    );
  }
}
