import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'ride_map_camera.dart';

/// Leaves the camera to the rider while a finger is on the map.
///
/// It only listens and never competes for a gesture, so the map receives every
/// touch as usual.
class CameraTouchListener extends StatefulWidget {
  const CameraTouchListener({
    required this.camera,
    required this.child,
    super.key,
  });

  final RideMapCamera camera;
  final Widget child;

  @override
  State<CameraTouchListener> createState() => _CameraTouchListenerState();
}

class _CameraTouchListenerState extends State<CameraTouchListener> {
  /// Where each finger came down.
  final _fingers = <int, Offset>{};

  void _onDown(PointerDownEvent event) {
    _fingers[event.pointer] = event.position;
    widget.camera.hold();
  }

  /// A finger that travels is looking around, one that taps is not.
  void _onMove(PointerMoveEvent event) {
    final start = _fingers[event.pointer];
    if (start != null && (event.position - start).distance > kTouchSlop) {
      widget.camera.stopFollowing();
    }
  }

  void _onUp(PointerEvent event) {
    _fingers.remove(event.pointer);
    if (_fingers.isEmpty) widget.camera.release();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: _onUp,
      onPointerCancel: _onUp,
      child: widget.child,
    );
  }
}
