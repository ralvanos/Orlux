import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/clock_math.dart';
import '../models/sundial_clock.dart';
import '../theme.dart';
import 'moon_phase_paint.dart';

class SundialClockFace extends StatelessWidget {
  const SundialClockFace({
    super.key,
    required this.time,
    this.size = 280,
    this.dim = false,
    this.use24Hour = true,
  });

  final DateTime time;
  final double size;
  final bool dim;
  final bool use24Hour;

  @override
  Widget build(BuildContext context) {
    final phase = SundialClock.moonPhase(time);
    final next = SundialClock.nextSolarEvent(time);
    final ice = dim ? const Color(0xFF8A5A28) : OrluxColors.ice;
    final label = dim ? const Color(0xFFB85C3A) : OrluxColors.onInk;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _SundialPainter(
              time: time,
              dim: dim,
              use24Hour: use24Hour,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '${next.label} in ${SundialClock.formatWait(next.wait)}'
          '  ·  ${SundialClock.moonPhaseLabel(phase)}',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: ice,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          SundialClock.sunIsUp(time)
              ? 'Day ${SundialClock.dayPercent(time)}%'
                  '  ·  ${SundialClock.moonIllumination(phase)}% moon'
              : 'Moon ${SundialClock.moonIsUp(time) ? 'up' : 'down'}'
                  '  ·  ${SundialClock.moonIllumination(phase)}% lit',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: label,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _SundialPainter extends CustomPainter {
  _SundialPainter({
    required this.time,
    required this.dim,
    required this.use24Hour,
  });

  final DateTime time;
  final bool dim;
  final bool use24Hour;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: dim
              ? const [Color(0xFF2A1A10), Color(0xFF120C08)]
              : const [Color(0xFF141A28), Color(0xFF070B12)],
        ).createShader(rect),
    );

    _paintHourTicks(canvas, center, radius);
    _paintSolarRing(canvas, center, radius);
    _paintMoonRing(canvas, center, radius);
    _paintNeedles(canvas, center, radius);
    _paintSunMarker(canvas, center, radius);
    _paintMoonMarker(canvas, center, radius);
    _paintCenter(canvas, center, radius);

    canvas.drawCircle(
      center,
      radius - 1.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = (dim ? const Color(0xFF8A5A28) : const Color(0xFF2A3548))
            .withValues(alpha: 0.9),
    );
  }

  void _paintHourTicks(Canvas canvas, Offset center, double radius) {
    final tick = Paint()
      ..color = (dim ? const Color(0xFFC47A4A) : const Color(0xFFD5DCEC))
          .withValues(alpha: 0.55)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (var hour = 0; hour < 24; hour++) {
      final angle = SundialClock.angleForHour(hour.toDouble());
      final outer = radius * 0.97;
      final inner = hour % 6 == 0 ? radius * 0.915 : radius * 0.94;
      canvas.drawLine(
        center + Offset(math.cos(angle), math.sin(angle)) * inner,
        center + Offset(math.cos(angle), math.sin(angle)) * outer,
        tick..strokeWidth = hour % 6 == 0 ? 2.2 : 1.2,
      );
    }

    const labels = {0: 'Midnight', 6: '6', 12: 'Noon', 18: '18'};
    for (final entry in labels.entries) {
      final angle = SundialClock.angleForHour(entry.key.toDouble());
      final at = center +
          Offset(math.cos(angle), math.sin(angle)) * radius * 0.855;
      final tp = TextPainter(
        text: TextSpan(
          text: entry.value,
          style: TextStyle(
            color: dim ? const Color(0xFFC47A4A) : const Color(0xFFE8EEF8),
            fontSize: entry.key % 12 == 0 ? radius * 0.058 : radius * 0.062,
            fontWeight: FontWeight.w700,
            fontFamily: 'Roboto',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
    }
  }

  void _paintSolarRing(Canvas canvas, Offset center, double radius) {
    const segments = 240;
    final ringRadius = radius * 0.70;
    final stroke = radius * 0.105;
    for (var i = 0; i < segments; i++) {
      final hour = i * 24 / segments;
      final start = SundialClock.angleForHour(hour);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: ringRadius),
        start,
        (2 * math.pi / segments) + 0.01,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.butt
          ..color = _periodColor(SundialClock.periodAt(time, hour)),
      );
    }
  }

  void _paintMoonRing(Canvas canvas, Offset center, double radius) {
    const segments = 240;
    final ringRadius = radius * 0.545;
    final stroke = radius * 0.038;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: ringRadius),
      0,
      2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = (dim ? const Color(0xFF3A2416) : const Color(0xFF1A2230)),
    );
    final moonPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt
      ..color = dim ? const Color(0xFFD8B48A) : const Color(0xFFE8EEF6);
    for (var i = 0; i < segments; i++) {
      final hour = i * 24 / segments;
      if (!SundialClock.hourInWindow(
        hour,
        SundialClock.moonWindow(time).rise,
        SundialClock.moonWindow(time).set,
      )) {
        continue;
      }
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: ringRadius),
        SundialClock.angleForHour(hour),
        (2 * math.pi / segments) + 0.01,
        false,
        moonPaint,
      );
    }
  }

  void _paintNeedles(Canvas canvas, Offset center, double radius) {
    final angle = SundialClock.angleForHour(SundialClock.hourOf(time));
    final dir = Offset(math.cos(angle), math.sin(angle));
    canvas.drawLine(
      center + dir * radius * 0.36,
      center + dir * radius * 0.64,
      Paint()
        ..color = (dim ? const Color(0xFFF0D59A) : Colors.white)
            .withValues(alpha: 0.9)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintSunMarker(Canvas canvas, Offset center, double radius) {
    final angle = SundialClock.angleForHour(SundialClock.hourOf(time));
    final at = center + Offset(math.cos(angle), math.sin(angle)) * radius * 0.70;
    final glow = dim ? const Color(0xFFC47A4A) : const Color(0xFFFFD56A);
    final up = SundialClock.sunIsUp(time);
    canvas.drawCircle(
      at,
      radius * 0.068,
      Paint()
        ..color = glow.withValues(alpha: up ? 0.40 : 0.12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(
      at,
      radius * 0.038,
      Paint()..color = up ? glow : glow.withValues(alpha: 0.35),
    );
    if (!up) return;
    final ray = Paint()
      ..color = glow
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawLine(
        at + Offset(math.cos(a), math.sin(a)) * radius * 0.046,
        at + Offset(math.cos(a), math.sin(a)) * radius * 0.066,
        ray,
      );
    }
  }

  void _paintMoonMarker(Canvas canvas, Offset center, double radius) {
    final angle = SundialClock.angleForHour(SundialClock.hourOf(time));
    final at =
        center + Offset(math.cos(angle), math.sin(angle)) * radius * 0.545;
    final phase = SundialClock.moonPhase(time);
    final moonColor = dim ? const Color(0xFFD8B48A) : const Color(0xFFE8EEF6);
    final night = dim ? const Color(0xFF1A100A) : const Color(0xFF0B1220);
    final r = radius * 0.038;
    final up = SundialClock.moonIsUp(time);
    paintMoonPhase(
      canvas: canvas,
      center: at,
      radius: r,
      phase: phase,
      lit: moonColor.withValues(alpha: up ? 1 : 0.45),
      dark: night,
    );
    canvas.drawCircle(
      at,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = moonColor.withValues(alpha: 0.7),
    );
  }

  void _paintCenter(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(
      center,
      radius * 0.34,
      Paint()..color = dim ? const Color(0xFF1A100A) : const Color(0xFF0B1018),
    );
    canvas.drawCircle(
      center,
      radius * 0.34,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = (dim ? const Color(0xFF8A5A28) : const Color(0xFF2C3A50)),
    );

    final timeText = ClockMath.formatHm(time, use24Hour: use24Hour);
    final dateText = _shortDate(time);
    final next = SundialClock.nextSolarEvent(time);
    final eventText =
        '${next.label}  ${ClockMath.formatHm(next.at, use24Hour: use24Hour)}';

    _paintCenteredText(
      canvas,
      timeText,
      center + Offset(0, -radius * 0.07),
      TextStyle(
        color: dim ? const Color(0xFFF0D59A) : OrluxColors.onInk,
        fontSize: radius * 0.13,
        fontWeight: FontWeight.w800,
        fontFamily: 'Roboto',
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    _paintCenteredText(
      canvas,
      dateText,
      center + Offset(0, radius * 0.035),
      TextStyle(
        color: dim ? const Color(0xFFC47A4A) : OrluxColors.ice,
        fontSize: radius * 0.055,
        fontWeight: FontWeight.w700,
        fontFamily: 'Roboto',
      ),
    );
    _paintCenteredText(
      canvas,
      eventText,
      center + Offset(0, radius * 0.105),
      TextStyle(
        color: dim ? const Color(0xFFB85C3A) : const Color(0xFFD5DCEC),
        fontSize: radius * 0.048,
        fontWeight: FontWeight.w600,
        fontFamily: 'Roboto',
      ),
    );
  }

  String _shortDate(DateTime time) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${weekdays[time.weekday - 1]} ${months[time.month - 1]} ${time.day}';
  }

  void _paintCenteredText(
    Canvas canvas,
    String text,
    Offset center,
    TextStyle style,
  ) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  Color _periodColor(SolarPeriod period) {
    if (dim) {
      return switch (period) {
        SolarPeriod.day => const Color(0xFFC47A4A),
        SolarPeriod.golden => const Color(0xFFB85C3A),
        SolarPeriod.civil => const Color(0xFF6A3A28),
        SolarPeriod.nautical => const Color(0xFF4A281C),
        SolarPeriod.astronomical => const Color(0xFF321C14),
        SolarPeriod.night => const Color(0xFF22140E),
      };
    }
    return switch (period) {
      SolarPeriod.day => const Color(0xFFF5C542),
      SolarPeriod.golden => const Color(0xFFF0A03A),
      SolarPeriod.civil => const Color(0xFF4F86C6),
      SolarPeriod.nautical => const Color(0xFF2F5F9A),
      SolarPeriod.astronomical => const Color(0xFF1C3E72),
      SolarPeriod.night => const Color(0xFF101828),
    };
  }

  @override
  bool shouldRepaint(covariant _SundialPainter oldDelegate) {
    return oldDelegate.time != time ||
        oldDelegate.dim != dim ||
        oldDelegate.use24Hour != use24Hour;
  }
}
