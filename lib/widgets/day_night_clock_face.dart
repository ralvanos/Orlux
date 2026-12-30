import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/clock_math.dart';
import '../models/sundial_clock.dart';
import '../theme.dart';
import 'moon_phase_paint.dart';

class DayNightClockFace extends StatelessWidget {
  const DayNightClockFace({
    super.key,
    required this.time,
    this.size = 260,
    this.dim = false,
    this.use24Hour = true,
  });

  final DateTime time;
  final double size;
  final bool dim;
  final bool use24Hour;

  @override
  Widget build(BuildContext context) {
    final day = SundialClock.sunIsUp(time);
    final period = SundialClock.periodAt(time, SundialClock.hourOf(time));
    final ice = dim ? const Color(0xFF8A5A28) : OrluxColors.ice;
    final label = dim ? const Color(0xFFB85C3A) : OrluxColors.onInk;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _DayNightPainter(time: time, dim: dim),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '${_periodLabel(period, day)}  ·  ${SundialClock.moonPhaseLabel(SundialClock.moonPhase(time))}',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: ice,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          ClockMath.formatClock(time, use24Hour: use24Hour),
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: label,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  String _periodLabel(SolarPeriod period, bool day) {
    return switch (period) {
      SolarPeriod.day => 'Day',
      SolarPeriod.golden => day ? 'Golden hour' : 'Night',
      SolarPeriod.civil => 'Civil twilight',
      SolarPeriod.nautical => 'Nautical twilight',
      SolarPeriod.astronomical => 'Astronomical twilight',
      SolarPeriod.night => 'Night',
    };
  }
}

class _DayNightPainter extends CustomPainter {
  _DayNightPainter({required this.time, required this.dim});

  final DateTime time;
  final bool dim;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.save();
    canvas.clipPath(Path()..addOval(rect));
    _paintSky(canvas, center, radius);
    _paintStars(canvas, center, radius);
    _paintSun(canvas, center, radius);
    _paintMoon(canvas, center, radius);
    _paintLand(canvas, center, radius);
    canvas.restore();
    canvas.drawCircle(
      center,
      radius - 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = dim ? const Color(0xFF8A5A28) : const Color(0xFF2A3548),
    );
  }

  void _paintSky(Canvas canvas, Offset center, double radius) {
    final period = SundialClock.periodAt(time, SundialClock.hourOf(time));
    final colors = dim
        ? const [Color(0xFF1A100A), Color(0xFF2A1A10), Color(0xFF120C08)]
        : switch (period) {
            SolarPeriod.day => const [
                Color(0xFF1E5A9A),
                Color(0xFF4F93C8),
                Color(0xFFB9D8F0),
              ],
            SolarPeriod.golden => const [
                Color(0xFF2A1A48),
                Color(0xFFC45A3A),
                Color(0xFFF0A060),
              ],
            SolarPeriod.civil => const [
                Color(0xFF1B2A4A),
                Color(0xFF3D5A88),
                Color(0xFFE08A4A),
              ],
            SolarPeriod.nautical => const [
                Color(0xFF0C1428),
                Color(0xFF1A2A4A),
                Color(0xFF3A4A72),
              ],
            SolarPeriod.astronomical => const [
                Color(0xFF080C18),
                Color(0xFF12182C),
                Color(0xFF1C2440),
              ],
            SolarPeriod.night => const [
                Color(0xFF050814),
                Color(0xFF10182C),
                Color(0xFF1A1430),
              ],
          };
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.4),
          radius: 1.1,
          colors: colors,
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  void _paintStars(Canvas canvas, Offset center, double radius) {
    final period = SundialClock.periodAt(time, SundialClock.hourOf(time));
    if (period == SolarPeriod.day || period == SolarPeriod.golden) return;
    final paint = Paint()
      ..color = (dim ? const Color(0xFFC47A4A) : const Color(0xFFE8EEF8))
          .withValues(alpha: period == SolarPeriod.night ? 0.9 : 0.45);
    const spots = [
      Offset(-0.58, -0.52),
      Offset(-0.22, -0.68),
      Offset(0.16, -0.62),
      Offset(0.48, -0.40),
      Offset(0.66, -0.12),
      Offset(-0.70, -0.10),
      Offset(0.34, -0.24),
      Offset(-0.40, -0.32),
      Offset(0.04, -0.48),
      Offset(-0.10, -0.22),
    ];
    for (var i = 0; i < spots.length; i++) {
      canvas.drawCircle(
        center + Offset(spots[i].dx * radius, spots[i].dy * radius),
        i.isEven ? 1.7 : 1.1,
        paint,
      );
    }
  }

  void _paintSun(Canvas canvas, Offset center, double radius) {
    if (!SundialClock.sunIsUp(time)) return;
    final t = SundialClock.sunDayProgress(time);
    final angle = math.pi - t * math.pi;
    final at = center +
        Offset(math.cos(angle) * radius * 0.62, -math.sin(angle) * radius * 0.50);
    final glow = dim ? const Color(0xFFC47A4A) : const Color(0xFFFFD56A);
    canvas.drawCircle(
      at,
      radius * 0.16,
      Paint()
        ..color = glow.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.drawCircle(at, radius * 0.08, Paint()..color = glow);
    final ray = Paint()
      ..color = glow
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      canvas.drawLine(
        at + Offset(math.cos(a), math.sin(a)) * radius * 0.11,
        at + Offset(math.cos(a), math.sin(a)) * radius * 0.155,
        ray,
      );
    }
  }

  void _paintMoon(Canvas canvas, Offset center, double radius) {
    final night = !SundialClock.sunIsUp(time);
    if (!night) return;
    final hour = SundialClock.hourOf(time);
    final t = night
        ? ((hour < 6 ? hour + 24 : hour) - 18) / 12
        : SundialClock.sunDayProgress(time);
    final wrapped = t.clamp(0.0, 1.0);
    final angle = math.pi - wrapped * math.pi;
    final lift = night ? 0.52 : 0.34;
    final at = center +
        Offset(math.cos(angle) * radius * 0.58, -math.sin(angle) * radius * lift);
    final phase = SundialClock.moonPhase(time);
    final moonColor = dim ? const Color(0xFFD8B48A) : const Color(0xFFE8EEF6);
    final shade = dim ? const Color(0xFF1A100A) : const Color(0xFF0B1220);
    final r = radius * 0.12;
    canvas.drawCircle(
      at,
      r * 1.4,
      Paint()
        ..color = moonColor.withValues(alpha: night ? 0.22 : 0.10)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    paintMoonPhase(
      canvas: canvas,
      center: at,
      radius: r,
      phase: phase,
      lit: moonColor,
      dark: shade,
    );
  }

  void _paintLand(Canvas canvas, Offset center, double radius) {
    final horizon = center.dy + radius * 0.28;
    final land = Path()
      ..moveTo(center.dx - radius, horizon)
      ..quadraticBezierTo(
        center.dx - radius * 0.4,
        horizon - radius * 0.08,
        center.dx,
        horizon + radius * 0.02,
      )
      ..quadraticBezierTo(
        center.dx + radius * 0.45,
        horizon + radius * 0.12,
        center.dx + radius,
        horizon - radius * 0.02,
      )
      ..lineTo(center.dx + radius, center.dy + radius)
      ..lineTo(center.dx - radius, center.dy + radius)
      ..close();
    canvas.drawPath(
      land,
      Paint()
        ..color = dim
            ? const Color(0xFF2A1A10)
            : SundialClock.sunIsUp(time)
                ? const Color(0xFF1E3A2C)
                : const Color(0xFF0C1410),
    );
  }

  @override
  bool shouldRepaint(covariant _DayNightPainter oldDelegate) {
    return oldDelegate.time != time || oldDelegate.dim != dim;
  }
}
