import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../controllers/ride_tracking/ride_tracking_bloc.dart';
import 'lost_link_strip.dart';
import 'restored_link_toast.dart';

/// News about the link to the captain, at the top of the screen: a strip for
/// as long as it is lost, and a toast when it returns.
class LinkMessages extends StatefulWidget {
  const LinkMessages({super.key});

  @override
  State<LinkMessages> createState() => _LinkMessagesState();
}

class _LinkMessagesState extends State<LinkMessages> {
  Timer? _toastTimer;
  bool _isToastVisible = false;

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  void _onLinkChanged(BuildContext context, RideTrackingState state) {
    _toastTimer?.cancel();
    // A trip that ended while the link was lost has bigger news.
    final isRestored = !state.isLost && state.isUnderWay;
    setState(() => _isToastVisible = isRestored);
    if (!isRestored) return;
    _toastTimer = Timer(context.tokens.durations.toastVisible, () {
      setState(() => _isToastVisible = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RideTrackingBloc, RideTrackingState>(
      listenWhen: _isLinkChanged,
      listener: _onLinkChanged,
      buildWhen: _isLinkChanged,
      builder: (context, state) {
        final snapshot = state.snapshot;
        return AnimatedSwitcher(
          duration: context.tokens.durations.message,
          transitionBuilder: _dropIn,
          layoutBuilder: _layOut,
          child: snapshot != null && state.isLost
              ? LostLinkStrip(lastUpdateAt: snapshot.receivedAt)
              : _isToastVisible
              ? const RestoredLinkToast()
              : const SizedBox.shrink(),
        );
      },
    );
  }

  static bool _isLinkChanged(RideTrackingState a, RideTrackingState b) =>
      a.isLost != b.isLost;

  static Widget _dropIn(Widget child, Animation<double> animation) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: animation.drive(
          Tween(begin: const Offset(0, -0.3), end: Offset.zero),
        ),
        child: child,
      ),
    );
  }

  static Widget _layOut(Widget? current, List<Widget> previous) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [...previous, ?current],
    );
  }
}
