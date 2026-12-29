import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/resources/tokens/app_tokens.dart';

/// The pictures on the map.
///
/// The map takes bitmaps only, so each one is drawn once for the density of
/// the screen and then reused on every frame.
class MarkerIcons {
  const MarkerIcons._({
    required this.pickup,
    required this.destination,
    required this.routeEnd,
    required this.car,
    required this.mutedCar,
  });

  static Future<MarkerIcons> draw({
    required AppTokens tokens,
    required double pixelRatio,
  }) async {
    final painter = _MarkerPainter(tokens, pixelRatio);
    final [pickup, destination, routeEnd, car, mutedCar] = await Future.wait([
      painter.pickup(),
      painter.destination(),
      painter.routeEnd(),
      painter.car(AppAssets.carIcon),
      painter.car(AppAssets.carMutedIcon),
    ]);
    return MarkerIcons._(
      pickup: pickup,
      destination: destination,
      routeEnd: routeEnd,
      car: car,
      mutedCar: mutedCar,
    );
  }

  final BitmapDescriptor pickup;
  final BitmapDescriptor destination;
  final BitmapDescriptor routeEnd;
  final BitmapDescriptor car;

  /// The car while its position is out of date.
  final BitmapDescriptor mutedCar;
}

class _MarkerPainter {
  const _MarkerPainter(this._tokens, this._pixelRatio);

  final AppTokens _tokens;
  final double _pixelRatio;

  Future<BitmapDescriptor> pickup() => _circle(
    diameter: _tokens.sizes.pickupMarker,
    border: _tokens.sizes.pickupMarkerBorder,
    borderColor: _tokens.colors.surface,
    fill: _tokens.colors.primary,
    shadow: _tokens.controlShadow.first,
  );

  Future<BitmapDescriptor> routeEnd() => _circle(
    diameter: _tokens.sizes.routeEndMarker,
    border: _tokens.sizes.routeEndMarkerBorder,
    borderColor: _tokens.colors.ink,
    fill: _tokens.colors.surface,
  );

  Future<BitmapDescriptor> destination() async {
    final height = _tokens.sizes.routePinHeight;
    final pin = await _loadSvg(AppAssets.destinationPin);
    final scale = height / pin.size.height;
    final image = _render(pin.size * scale, (canvas) {
      canvas
        ..scale(scale)
        ..drawPicture(pin.picture);
    });
    return image.whenComplete(pin.picture.dispose);
  }

  /// A white disc with the car on it. The shadow is even on all sides,
  /// because the marker turns with the road.
  Future<BitmapDescriptor> car(String asset) async {
    final sizes = _tokens.sizes;
    final car = await _loadSvg(asset);
    final side = sizes.carMarker + sizes.markerMargin * 2;
    final center = Offset(side / 2, side / 2);
    final image = _render(Size.square(side), (canvas) {
      final shadow = BoxShadow(
        color: _tokens.colors.markerShadow,
        blurRadius: _tokens.controlShadow.first.blurRadius,
      );
      canvas
        ..drawCircle(center, sizes.carMarker / 2, shadow.toPaint())
        ..drawCircle(
          center,
          sizes.carMarker / 2,
          Paint()..color = _tokens.colors.surface,
        )
        ..clipRect(
          Rect.fromCenter(
            center: center,
            width: sizes.carIcon,
            height: sizes.carIcon,
          ),
        )
        ..translate(
          center.dx - car.size.width / 2,
          center.dy - car.size.height / 2,
        )
        ..drawPicture(car.picture);
    });
    return image.whenComplete(car.picture.dispose);
  }

  Future<BitmapDescriptor> _circle({
    required double diameter,
    required double border,
    required Color borderColor,
    required Color fill,
    BoxShadow? shadow,
  }) {
    final side = diameter + _tokens.sizes.markerMargin * 2;
    final center = Offset(side / 2, side / 2);
    return _render(Size.square(side), (canvas) {
      if (shadow != null) {
        canvas.drawCircle(
          center + shadow.offset,
          diameter / 2,
          shadow.toPaint(),
        );
      }
      canvas
        ..drawCircle(center, diameter / 2, Paint()..color = borderColor)
        ..drawCircle(center, diameter / 2 - border, Paint()..color = fill);
    });
  }

  Future<PictureInfo> _loadSvg(String asset) =>
      vg.loadPicture(SvgAssetLoader(asset), null);

  Future<BitmapDescriptor> _render(
    Size size,
    void Function(Canvas canvas) paint,
  ) async {
    final recorder = ui.PictureRecorder();
    paint(Canvas(recorder)..scale(_pixelRatio));
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (size.width * _pixelRatio).ceil(),
      (size.height * _pixelRatio).ceil(),
    );
    picture.dispose();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (data == null) return BitmapDescriptor.defaultMarker;
    return BitmapDescriptor.bytes(
      data.buffer.asUint8List(),
      imagePixelRatio: _pixelRatio,
    );
  }
}
