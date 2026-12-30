import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/clock_math.dart';
import '../models/venice_clock.dart';
import '../theme.dart';
import 'moon_phase_paint.dart';

class VeniceClockFace extends StatelessWidget {
  const VeniceClockFace({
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
    final ice = dim ? const Color(0xFF8A5A28) : OrluxColors.ice;
    final label = dim ? const Color(0xFFB85C3A) : OrluxColors.onInk;
    final drum = dim ? const Color(0xFF1A120C) : const Color(0xFF163A6B);
    final gold = dim ? const Color(0xFFC47A4A) : OrluxColors.aurora;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Drum(
              label: VeniceClock.panelHourRoman(time),
              fill: drum,
              ink: gold,
            ),
            const SizedBox(width: 10),
            _Drum(
              label: VeniceClock.panelMinuteLabel(time),
              fill: drum,
              ink: gold,
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _VenicePainter(time: time, dim: dim),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Italian ${VeniceClock.romanItalianHour(time)}'
          '  ·  ${VeniceClock.zodiacSign(time)}'
          '  ·  ${VeniceClock.months[time.month - 1]} ${time.day}',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: ice,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              ClockMath.formatClock(time, use24Hour: use24Hour),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: label,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'How to read this clock',
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              onPressed: () => _showVeniceHelp(context, label),
              icon: Icon(
                Icons.info_outline,
                size: 18,
                color: label.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Drum extends StatelessWidget {
  const _Drum({
    required this.label,
    required this.fill,
    required this.ink,
  });

  final String label;
  final Color fill;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: ink, width: 1.4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: ink,
          fontWeight: FontWeight.w800,
          fontSize: 16,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

void _showVeniceHelp(BuildContext context, Color label) {
  showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: OrluxColors.card,
        title: const Text('Reading the Venice clock'),
        content: SingleChildScrollView(
          child: Text(
            'This face follows the astronomical dial of the Torre '
            'dell\'Orologio on Piazza San Marco. The gilded sun ray points '
            'to Roman hours I–XXIV on the outer ring. I sits on the right.\n\n'
            'The clock uses ora Italica: the day begins at sunset. XXIV is '
            'sunset. XII is about 12 hours after sunset, near sunrise. The '
            'number is how many hours have passed since sunset, so at noon '
            'it depends on yesterday\'s sunset. In winter Venice that is '
            'about XIX; in summer it is about XV.\n\n'
            'The two drums above the dial are Luigi De Lucia\'s 1858 panels. '
            'The left drum shows the civil hour in Roman numerals I–XII. The '
            'right drum shows minutes in 5-minute steps: 00, 05, 10, … 55.\n\n'
            'Inside the hour ring, the zodiac turns so the sun ray sits in '
            'the current sign. Early January is Capricorn. The same ring '
            'carries the month and day. At the center, the gold-and-dark '
            'moon shows the current phase.\n\n'
            'Sunset uses Venice at 45.4°, because Orlux does not request '
            'location. The digital time beside this icon is the civil clock.',
            style: TextStyle(color: label, height: 1.35),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}

class _VenicePainter extends CustomPainter {
  _VenicePainter({required this.time, required this.dim});

  final DateTime time;
  final bool dim;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    final enamel = dim ? const Color(0xFF1A120C) : const Color(0xFF163A6B);
    final marble = dim ? const Color(0xFF8A5A28) : const Color(0xFFD8CBB0);
    final gold = dim ? const Color(0xFFC47A4A) : OrluxColors.aurora;
    final ink = dim ? const Color(0xFFC47A4A) : OrluxColors.onInk;
    final star = dim ? const Color(0xFFC47A4A) : const Color(0xFFE8EEF8);

    canvas.drawCircle(center, radius, Paint()..color = marble);
    canvas.drawCircle(center, radius * 0.90, Paint()..color = enamel);

    const stars = [
      Offset(-0.42, -0.18),
      Offset(0.36, -0.28),
      Offset(-0.22, 0.34),
      Offset(0.28, 0.30),
      Offset(-0.08, -0.46),
      Offset(0.48, 0.06),
      Offset(-0.50, 0.12),
      Offset(0.10, 0.48),
    ];
    final starPaint = Paint()..color = star.withValues(alpha: 0.8);
    for (final spot in stars) {
      canvas.drawCircle(
        center + Offset(spot.dx * radius, spot.dy * radius),
        radius * 0.012,
        starPaint,
      );
    }

    final hourPaint = TextPainter(textDirection: TextDirection.ltr);
    for (var hour = 1; hour <= 24; hour++) {
      final angle = VeniceClock.hourAngle(hour);
      final at = center +
          Offset(math.cos(angle), math.sin(angle)) * (radius * 0.945);
      hourPaint.text = TextSpan(
        text: VeniceClock.romanHours[hour - 1],
        style: TextStyle(
          color: const Color(0xFF2A2118),
          fontSize: radius * (hour >= 10 ? 0.055 : 0.062),
          fontWeight: FontWeight.w800,
          fontFamily: 'Roboto',
        ),
      );
      hourPaint.layout();
      hourPaint.paint(
        canvas,
        at - Offset(hourPaint.width / 2, hourPaint.height / 2),
      );
    }

    final sunAngle = VeniceClock.sunAngle(time);
    final sign = VeniceClock.zodiacIndex(time);
    for (var i = 0; i < 12; i++) {
      final delta = (i - sign) * (2 * math.pi / 12);
      final angle = sunAngle - delta;
      final at = center +
          Offset(math.cos(angle), math.sin(angle)) * (radius * 0.72);
      final active = i == sign;
      hourPaint.text = TextSpan(
        text: VeniceClock.zodiacShort[i],
        style: TextStyle(
          color: active ? gold : ink.withValues(alpha: 0.7),
          fontSize: radius * 0.055,
          fontWeight: active ? FontWeight.w800 : FontWeight.w600,
          fontFamily: 'Roboto',
        ),
      );
      hourPaint.layout();
      hourPaint.paint(
        canvas,
        at - Offset(hourPaint.width / 2, hourPaint.height / 2),
      );
    }

    for (var i = 0; i < 12; i++) {
      final monthAngle = -math.pi / 2 + i * (2 * math.pi / 12);
      final at = center +
          Offset(math.cos(monthAngle), math.sin(monthAngle)) * (radius * 0.54);
      final active = i == time.month - 1;
      hourPaint.text = TextSpan(
        text: VeniceClock.months[i],
        style: TextStyle(
          color: active ? gold : ink.withValues(alpha: 0.55),
          fontSize: radius * 0.042,
          fontWeight: active ? FontWeight.w800 : FontWeight.w600,
          fontFamily: 'Roboto',
        ),
      );
      hourPaint.layout();
      hourPaint.paint(
        canvas,
        at - Offset(hourPaint.width / 2, hourPaint.height / 2),
      );
    }

    hourPaint.text = TextSpan(
      text: '${time.day}',
      style: TextStyle(
        color: gold,
        fontSize: radius * 0.08,
        fontWeight: FontWeight.w800,
        fontFamily: 'Roboto',
      ),
    );
    hourPaint.layout();
    hourPaint.paint(
      canvas,
      center + Offset(-hourPaint.width / 2, radius * 0.28),
    );

    paintMoonPhase(
      canvas: canvas,
      center: center,
      radius: radius * 0.13,
      phase: VeniceClock.moonPhase(time),
      lit: gold,
      dark: dim ? const Color(0xFF2A1C12) : const Color(0xFF0B1A33),
    );
    canvas.drawCircle(
      center,
      radius * 0.13,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = gold,
    );

    final rayEnd = center +
        Offset(math.cos(sunAngle), math.sin(sunAngle)) * (radius * 0.86);
    final sunAt = center +
        Offset(math.cos(sunAngle), math.sin(sunAngle)) * (radius * 0.38);
    canvas.drawLine(
      center,
      rayEnd,
      Paint()
        ..color = gold
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(sunAt, radius * 0.055, Paint()..color = gold);
    canvas.drawCircle(
      sunAt,
      radius * 0.055,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = marble,
    );
  }

  @override
  bool shouldRepaint(covariant _VenicePainter oldDelegate) {
    return oldDelegate.time != time || oldDelegate.dim != dim;
  }
}
