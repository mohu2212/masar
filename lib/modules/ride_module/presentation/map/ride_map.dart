import 'dart:async';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_translation_keys.dart';
import '../../../../core/constants/riyadh.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/geo/geo_point.dart';
import '../../domain/entities/trip_snapshot_entity.dart';
import '../controllers/ride_plan/ride_plan_bloc.dart';
import '../controllers/ride_stage.dart';
import '../controllers/ride_tracking/ride_tracking_bloc.dart';
import 'camera_touch_listener.dart';
import 'car_motion.dart';
import 'geo_point_extensions.dart';
import 'marker_icons.dart';
import 'ride_map_camera.dart';
import 'ride_overlays.dart';

/// The map with everything that lives on it.
///
/// It connects three parts that do not know each other: the camera, the
/// moving car and the drawings. Google Maps only shows the map here; places
/// and routes come from OSRM.
class RideMap extends StatefulWidget {
  const RideMap({
    required this.stage,
    required this.camera,
    required this.padding,
    super.key,
  });

  final RideStage stage;
  final RideMapCamera camera;

  /// The part of the map covered by the card and the status bar. The middle
  /// of what is left is where the pin points.
  final EdgeInsets padding;

  @override
  State<RideMap> createState() => _RideMapState();
}

class _RideMapState extends State<RideMap> with SingleTickerProviderStateMixin {
  late final CarMotion _motion;
  late final AppLifecycleListener _lifecycle;
  bool _isAppHidden = false;

  double? _pixelRatio;
  MarkerIcons? _icons;
  String? _style;

  RidePlanBloc get _plan => context.read<RidePlanBloc>();
  RideTrackingBloc get _tracking => context.read<RideTrackingBloc>();

  @override
  void initState() {
    super.initState();
    _motion = CarMotion(vsync: this)..pose.addListener(_followCar);
    _lifecycle = AppLifecycleListener(onHide: _onHide, onShow: _onShow);
    widget.camera.isMoving.addListener(_reportPin);
    // The map opens on a real place, so its name can be looked up right away.
    _reportPin();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    if (pixelRatio == _pixelRatio) return;
    _pixelRatio = pixelRatio;
    unawaited(_loadPictures(pixelRatio));
  }

  @override
  void didUpdateWidget(RideMap old) {
    super.didUpdateWidget(old);
    if (widget.stage != old.stage) {
      unawaited(_afterNextLayout(() => _showStage(from: old.stage)));
    } else if (widget.padding != old.padding) {
      unawaited(_afterNextLayout(_keepPlaceUnderPin));
    }
  }

  @override
  void dispose() {
    widget.camera.isMoving.removeListener(_reportPin);
    widget.camera.detach();
    _lifecycle.dispose();
    _motion.dispose();
    super.dispose();
  }

  Future<void> _loadPictures(double pixelRatio) async {
    final (style, icons) = await (
      rootBundle.loadString(AppAssets.mapStyle),
      MarkerIcons.draw(tokens: context.tokens, pixelRatio: pixelRatio),
    ).wait;
    if (!mounted) return;
    setState(() {
      _style = style;
      _icons = icons;
    });
  }

  /// Waits until the map knows how much of it the new card covers.
  ///
  /// The card is measured at the end of this frame, and the map hears about
  /// it in the next one. A movement sent earlier aims at the old middle.
  Future<void> _afterNextLayout(VoidCallback move) async {
    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) move();
  }

  void _showStage({required RideStage from}) {
    final plan = _plan.state;
    final (pickup, destination) = (plan.pickup, plan.destination);
    switch (widget.stage) {
      case RideStage.pickup:
        // Coming back shows the place chosen before. After a trip there is
        // none, and the next one starts where this one ended.
        _bringUnderPin(plan.place?.point ?? widget.camera.target);
      case RideStage.destination when pickup != null:
        _bringUnderPin(
          plan.place?.point ?? Riyadh.suggestedDestinationFrom(pickup.point),
        );
      case RideStage.routeLoading when pickup != null && destination != null:
        widget.camera.showAll([pickup.point, destination.point]);
      case RideStage.preview:
        widget.camera.showAll([
          ?pickup?.point,
          ?destination?.point,
          ...?plan.route?.path.points,
        ]);
      // Not when the link returns: the rider may be looking elsewhere.
      case RideStage.tracking when from != RideStage.lost:
        final start = _tracking.state.trip?.route.path.start;
        if (start != null) widget.camera.startFollowing(start);
      case _:
        break;
    }
  }

  void _bringUnderPin(GeoPoint point) {
    // A map that does not move does not report where it stopped either.
    if (!widget.camera.glideTo(point)) _reportPin();
  }

  void _keepPlaceUnderPin() {
    final plan = _plan.state;
    final place = plan.place;
    if (widget.stage.isChoosing && plan.isPlaceKnown && place != null) {
      widget.camera.keepAt(place.point);
    }
  }

  /// Tells the plan what the pin is doing.
  void _reportPin() {
    if (!widget.stage.isChoosing) return;
    final camera = widget.camera;
    _plan.add(
      camera.isMoving.value
          ? const LiftPinEvent()
          : DropPinEvent(camera.target),
    );
  }

  void _moveCar(RideTrackingState state) {
    final (trip, snapshot) = (state.trip, state.snapshot);
    if (trip == null || snapshot == null) {
      _motion.clear();
    } else if (snapshot.link == TripLink.lost) {
      _motion.hold();
    } else if (!_isAppHidden) {
      _motion.driveTo(snapshot.distanceAlong, path: trip.route.path);
    }
  }

  void _followCar() {
    final car = _motion.pose.value;
    if (car != null) widget.camera.follow(car.point);
  }

  void _onHide() {
    _isAppHidden = true;
    _motion.hold();
  }

  /// The car catches up with whatever happened in the meantime.
  void _onShow() {
    _isAppHidden = false;
    _moveCar(_tracking.state);
  }

  @override
  Widget build(BuildContext context) {
    final icons = _icons;
    final (pickup, destination, route) = context.select(
      (RidePlanBloc plan) =>
          (plan.state.pickup, plan.state.destination, plan.state.route),
    );
    return BlocListener<RideTrackingBloc, RideTrackingState>(
      listenWhen: (before, after) => before.snapshot != after.snapshot,
      listener: (_, state) => _moveCar(state),
      child: Semantics(
        label: context.tr(AppTranslationKeys.mapLabel),
        child: icons == null
            ? const SizedBox.expand()
            : CameraTouchListener(
                camera: widget.camera,
                child: _LiveMap(
                  motion: _motion,
                  camera: widget.camera,
                  padding: widget.padding,
                  style: _style,
                  overlays: RideOverlays(
                    stage: widget.stage,
                    pickup: pickup,
                    destination: destination,
                    route: route,
                    icons: icons,
                    tokens: context.tokens,
                  ),
                ),
              ),
      ),
    );
  }
}

/// The only widget that rebuilds while the car moves.
class _LiveMap extends StatelessWidget {
  const _LiveMap({
    required this.motion,
    required this.camera,
    required this.overlays,
    required this.padding,
    required this.style,
  });

  static const _zoomLimits = MinMaxZoomPreference(10, 19);

  static final _cityLimits = CameraTargetBounds(
    [Riyadh.southWest, Riyadh.northEast].toLatLngBounds(),
  );

  final CarMotion motion;
  final RideMapCamera camera;
  final RideOverlays overlays;
  final EdgeInsets padding;
  final String? style;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: motion.pose,
      builder: (context, car, _) => GoogleMap(
        initialCameraPosition: camera.position,
        onMapCreated: camera.attach,
        onCameraMove: camera.onMove,
        onCameraIdle: camera.onIdle,
        style: style,
        padding: padding,
        markers: overlays.markersWith(car),
        polylines: overlays.linesWith(car),
        cameraTargetBounds: _cityLimits,
        minMaxZoomPreference: _zoomLimits,
        // Keeps the Google logo on the left, where the buttons leave it room.
        layoutDirection: TextDirection.ltr,
        rotateGesturesEnabled: false,
        tiltGesturesEnabled: false,
        compassEnabled: false,
        mapToolbarEnabled: false,
        zoomControlsEnabled: false,
        myLocationButtonEnabled: false,
        buildingsEnabled: false,
      ),
    );
  }
}
