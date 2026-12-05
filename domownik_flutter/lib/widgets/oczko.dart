// Used by the tab shell and the features (HANDOFF steps 4+). Remove this line once something imports it.
// ignore_for_file: unused-files, unused-code
import "dart:math" as math;

import "package:flutter/widgets.dart";

import "../config/spacing_config.dart";
import "../theme/theme_context.dart";

/// The Domownik mark from Bolesławiec pottery: dotted ring, mustard disc and centre (docs/design/components/Oczko.md).
/// One per screen.
class Oczko extends StatelessWidget {
  const Oczko({this.size = AppSizes.oczkoLarge, this.ringOpacity = 1, super.key});

  final double size;

  /// `AppOpacity.oczkoRing` inside cards.
  final double ringOpacity;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: OczkoPainter(
          ring: c.oczkoRing.withValues(alpha: ringOpacity),
          disc: c.oczkoDisc,
          center: c.oczkoCenter,
        ),
      ),
    );
  }
}

class OczkoPainter extends CustomPainter {
  const OczkoPainter({required this.ring, required this.disc, required this.center});

  final Color ring;
  final Color disc;
  final Color center;

  // Proportions from the spec: disc 0.64 r, centre 0.23 r, a dot every ~9 px at 104 px.
  static const _discRatio = 0.64;
  static const _centerRatio = 0.23;
  static const _referenceSize = 104.0;
  static const _referenceDotSpacing = 9.0;
  static const _dotRatio = 0.028;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final origin = size.center(Offset.zero);
    final dotRadius = r * 2 * _dotRatio;
    final ringRadius = r - dotRadius;
    final spacing = _referenceDotSpacing * (size.shortestSide / _referenceSize);
    final count = (2 * math.pi * ringRadius / spacing).round();
    final ringPaint = Paint()..color = ring;
    for (var i = 0; i < count; i++) {
      final angle = 2 * math.pi * i / count;
      canvas.drawCircle(origin + Offset(math.cos(angle), math.sin(angle)) * ringRadius, dotRadius, ringPaint);
    }
    canvas
      ..drawCircle(origin, r * _discRatio, Paint()..color = disc)
      ..drawCircle(origin, r * _centerRatio, Paint()..color = center);
  }

  @override
  bool shouldRepaint(OczkoPainter oldDelegate) =>
      ring != oldDelegate.ring || disc != oldDelegate.disc || center != oldDelegate.center;
}
