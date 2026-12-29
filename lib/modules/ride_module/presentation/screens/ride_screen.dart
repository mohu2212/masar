import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_translation_keys.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../controllers/ride_plan/ride_plan_bloc.dart';
import '../controllers/ride_stage.dart';
import '../controllers/ride_tracking/ride_tracking_bloc.dart';
import '../map/ride_map.dart';
import '../map/ride_map_camera.dart';
import 'widgets/card/ride_card.dart';
import 'widgets/messages/link_messages.dart';
import 'widgets/selection_pin.dart';
import 'widgets/trip_controls.dart';

/// The whole app: a full-screen map with one card over it.
class RideScreen extends StatefulWidget {
  const RideScreen({super.key});

  @override
  State<RideScreen> createState() => _RideScreenState();
}

class _RideScreenState extends State<RideScreen> {
  final _camera = RideMapCamera();

  /// Decides which part of the map is free, and so where the pin points.
  final _cardHeight = ValueNotifier<double>(0);

  @override
  void dispose() {
    _camera.dispose();
    _cardHeight.dispose();
    super.dispose();
  }

  void _stepBack(RideStage stage) {
    if (stage == RideStage.startError) {
      // Closes the failed trip, which brings the preview back.
      context.read<RideTrackingBloc>().add(const LeaveTripEvent());
    } else {
      context.read<RidePlanBloc>().add(const StepBackEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final space = tokens.space;
    final insets = MediaQuery.viewPaddingOf(context);
    // The design leaves room for the home indicator. Three buttons need more.
    final bottomGap = insets.bottom > space.cardBottom
        ? insets.bottom + space.sm
        : space.cardBottom;
    final stage = context.watchRideStage();
    return PopScope(
      canPop: !stage.canStepBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _stepBack(stage);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        // Android puts a grey strip behind the clock unless told not to.
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: tokens.colors.statusBar,
        ),
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
              Positioned.fill(
                child: ValueListenableBuilder(
                  valueListenable: _cardHeight,
                  builder: (context, cardHeight, _) => _MapArea(
                    stage: stage,
                    camera: _camera,
                    padding: EdgeInsets.only(
                      top: insets.top + space.mapTop,
                      bottom: bottomGap + cardHeight + space.sm,
                    ),
                  ),
                ),
              ),
              const Align(
                alignment: Alignment.topCenter,
                child: _StatusBarScrim(),
              ),
              Positioned(
                left: space.lg,
                right: space.lg,
                bottom: bottomGap,
                child: _BottomArea(
                  stage: stage,
                  onRecenter: _camera.recenter,
                  onCardHeightChanged: (height) => _cardHeight.value = height,
                ),
              ),
              // On top: with very large text the map buttons reach this high.
              Positioned(
                top: insets.top + space.messageTop,
                left: space.lg,
                right: space.lg,
                child: stage.canStepBack
                    ? _BackButton(onPressed: () => _stepBack(stage))
                    : const LinkMessages(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The map, and the pin over the middle of its free part.
class _MapArea extends StatelessWidget {
  const _MapArea({
    required this.stage,
    required this.camera,
    required this.padding,
  });

  final RideStage stage;
  final RideMapCamera camera;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    // The camera stays where it is on arrival, so the map slides with the card
    // instead of hopping. At the other stages it glides to another place, and
    // has to know the new middle before it leaves.
    return TweenAnimationBuilder(
      tween: EdgeInsetsTween(end: padding),
      duration: stage == RideStage.arrived
          ? context.motion(context.tokens.durations.cardSwitch)
          : Duration.zero,
      curve: Curves.easeOutCubic,
      builder: (context, padding, _) => Stack(
        children: [
          Positioned.fill(
            child: RideMap(stage: stage, camera: camera, padding: padding),
          ),
          if (stage.isChoosing)
            Positioned.fill(
              child: Padding(
                padding: padding,
                child: Center(
                  child: SelectionPin(
                    isPickup: stage == RideStage.pickup,
                    isMapMoving: camera.isMoving,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Keeps the clock and the battery readable over a busy map.
class _StatusBarScrim extends StatelessWidget {
  const _StatusBarScrim();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return IgnorePointer(
      child: SizedBox(
        width: double.infinity,
        height: tokens.sizes.statusScrim,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [tokens.colors.statusScrim, tokens.colors.statusScrimEnd],
            ),
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: RoundIconButton(
        icon: AppAssets.backIcon,
        label: context.tr(AppTranslationKeys.backLabel),
        onPressed: onPressed,
      ),
    );
  }
}

/// The card, and what floats right above it.
class _BottomArea extends StatelessWidget {
  const _BottomArea({
    required this.stage,
    required this.onRecenter,
    required this.onCardHeightChanged,
  });

  final RideStage stage;
  final VoidCallback onRecenter;
  final ValueChanged<double> onCardHeightChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final screenHeight = MediaQuery.sizeOf(context).height;
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: tokens.sizes.cardMaxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: tokens.space.sm,
          children: [
            if (stage.isUnderWay)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: EdgeInsets.only(bottom: tokens.space.mapLogo),
                  child: TripControls(
                    isLost: stage == RideStage.lost,
                    onRecenter: onRecenter,
                  ),
                ),
              ),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: screenHeight * tokens.sizes.cardMaxHeightFactor,
              ),
              child: RideCard(onHeightChanged: onCardHeightChanged),
            ),
          ],
        ),
      ),
    );
  }
}
