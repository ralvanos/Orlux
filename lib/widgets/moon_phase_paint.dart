import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Draws a moon disk for [phase] 0 new, 0.5 full, 1 new again.
void paintMoonPhase({
  required Canvas canvas,
  required Offset center,
  required double radius,
  required double phase,
  required Color lit,
  required Color dark,
}) {
  canvas.drawCircle(center, radius, Paint()..color = dark);
  canvas.save();
  canvas.clipPath(
    Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
  );

  if (phase > 0.47 && phase < 0.53) {
    canvas.drawCircle(center, radius, Paint()..color = lit);
    canvas.restore();
    return;
  }
  if (phase < 0.03 || phase > 0.97) {
    canvas.restore();
    return;
  }

  final waxing = phase < 0.5;
  canvas.drawRect(
    Rect.fromLTRB(
      waxing ? center.dx : center.dx - radius,
      center.dy - radius,
      waxing ? center.dx + radius : center.dx,
      center.dy + radius,
    ),
    Paint()..color = lit,
  );

  final ellipseW =
      (radius * 2 * math.cos(phase * 2 * math.pi)).abs().clamp(0.0, radius * 2);
  final ellipse = Rect.fromCenter(
    center: center,
    width: ellipseW,
    height: radius * 2,
  );
  final crescent = waxing ? phase < 0.25 : phase > 0.75;
  canvas.drawOval(
    ellipse,
    Paint()..color = crescent ? dark : lit,
  );
  canvas.restore();
}
