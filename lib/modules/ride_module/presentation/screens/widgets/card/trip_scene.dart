import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/constants/app_assets.dart';
import '../../../../../../core/extensions/context_extensions.dart';
import 'road_painter.dart';
import 'trip_road.dart';

/// The trip as a picture: one road in front of the Riyadh skyline, from the
/// pickup to the destination.
///
/// It is the same road in every state of the card. The rider sees it being
/// looked for, found, driven and finished. The words around it say the same,
/// so a screen reader skips the picture.
class TripScene extends StatelessWidget {
  const TripScene({required this.road, this.position, super.key});

  final TripRoad road;

  /// How far the car is along the road, from 0 to 1. Null before there is one.
  final double? position;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SizedBox(
      height: tokens.sizes.scene,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(child: _Skyline()),
          // It moves almost all the time; the rest of the card does not.
          RepaintBoundary(
            child: TweenAnimationBuilder(
              tween: Tween(end: position ?? 0),
              duration: context.motion(tokens.durations.progress),
              builder: (context, position, pin) => Stack(
                fit: StackFit.expand,
                children: [
                  _Road(road: road, position: position),
                  ?pin,
                  _Car(
                    road: road,
                    position: position,
                    isVisible: this.position != null,
                  ),
                ],
              ),
              child: _Pin(road: road),
            ),
          ),
        ],
      ),
    );
  }
}

/// Buildings of the city on the horizon, the Kingdom Tower and Al Faisaliah
/// among them.
class _Skyline extends StatelessWidget {
  const _Skyline();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final (sizes, space) = (tokens.sizes, tokens.space);
    return Padding(
      // Between the two ends of the road, not behind them.
      padding: EdgeInsetsDirectional.only(
        start: sizes.roadStart + space.xxs,
        end: sizes.tripPinWidth + space.xxs,
        bottom: sizes.scene - sizes.sceneGround,
      ),
      child: SvgPicture.asset(
        AppAssets.skyline,
        alignment: Alignment.bottomCenter,
        excludeFromSemantics: true,
      ),
    );
  }
}

class _Road extends StatefulWidget {
  const _Road({required this.road, required this.position});

  final TripRoad road;
  final double position;

  @override
  State<_Road> createState() => _RoadState();
}

class _RoadState extends State<_Road> with SingleTickerProviderStateMixin {
  late final _step = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _moveDashes();
  }

  @override
  void didUpdateWidget(_Road oldWidget) {
    super.didUpdateWidget(oldWidget);
    _moveDashes();
  }

  @override
  void dispose() {
    _step.dispose();
    super.dispose();
  }

  /// The dashes run to the destination while the road is looked for.
  void _moveDashes() {
    final period = context.motion(context.tokens.durations.roadStep);
    final isMoving =
        widget.road == TripRoad.searching && period > Duration.zero;
    if (isMoving == _step.isAnimating) return;
    if (isMoving) {
      _step.repeat(period: period);
    } else {
      _step.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final (sizes, space) = (tokens.sizes, tokens.space);
    final road = widget.road;
    final pin = road.hasPin ? sizes.tripPinWidth : 0.0;
    return TweenAnimationBuilder(
      tween: RoadLookTween(end: RoadLook.of(road, tokens)),
      duration: context.motion(tokens.durations.cardSwitch),
      builder: (context, look, _) => CustomPaint(
        painter: RoadPainter(
          look: look,
          sizes: sizes,
          textDirection: Directionality.of(context),
          position: widget.position,
          carInset:
              sizes.tripCarWidth / 2 + (road.hasPin ? pin + space.xxs : 0),
          endInset: pin / 2,
          isBroken: road == TripRoad.broken,
          step: _step,
        ),
      ),
    );
  }
}

/// Stands on the end of the road.
class _Pin extends StatelessWidget {
  const _Pin({required this.road});

  final TripRoad road;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final sizes = tokens.sizes;
    return Padding(
      padding: EdgeInsets.only(bottom: sizes.scene - sizes.sceneGround),
      child: Align(
        alignment: AlignmentDirectional.bottomEnd,
        child: AnimatedScale(
          scale: road.hasPin ? 1 : 0,
          alignment: Alignment.bottomCenter,
          duration: context.motion(tokens.durations.cardSwitch),
          curve: Curves.easeOutBack,
          child: SvgPicture.asset(
            AppAssets.tripPin,
            width: sizes.tripPinWidth,
            height: sizes.tripPinHeight,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}

/// Drives between the two ends of the road without covering them.
class _Car extends StatelessWidget {
  const _Car({
    required this.road,
    required this.position,
    required this.isVisible,
  });

  final TripRoad road;
  final double position;
  final bool isVisible;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final (sizes, space) = (tokens.sizes, tokens.space);
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: sizes.roadStart + space.xxs,
        end: road.hasPin ? sizes.tripPinWidth + space.xxs : 0,
        bottom: sizes.scene - sizes.sceneGround + sizes.roadWidth / 2,
      ),
      child: Align(
        alignment: AlignmentDirectional(position * 2 - 1, 1),
        child: AnimatedOpacity(
          opacity: isVisible ? 1 : 0,
          duration: context.motion(tokens.durations.cardSwitch),
          child: SvgPicture.asset(
            AppAssets.tripCar,
            width: sizes.tripCarWidth,
            height: sizes.tripCarHeight,
            // Drawn driving to the right, the way a left-to-right text runs.
            matchTextDirection: true,
            excludeFromSemantics: true,
            colorFilter: ColorFilter.mode(
              road == TripRoad.lost
                  ? tokens.colors.tripCarLost
                  : tokens.colors.onTicket,
              BlendMode.srcIn,
            ),
          ),
        ),
      ),
    );
  }
}
