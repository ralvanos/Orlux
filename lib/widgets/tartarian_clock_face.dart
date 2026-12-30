import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/clock_math.dart';
import '../models/tartarian_clock.dart';
import '../theme.dart';

class TartarianClockFace extends StatelessWidget {
  const TartarianClockFace({
    super.key,
    required this.time,
    this.size = 240,
    this.dim = false,
    this.use24Hour = true,
  });

  final DateTime time;
  final double size;
  final bool dim;
  final bool use24Hour;

  @override
  Widget build(BuildContext context) {
    final label = dim ? const Color(0xFFB85C3A) : OrluxColors.onInk;
    final ice = dim ? const Color(0xFF8A5A28) : OrluxColors.ice;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _TartarianPainter(time: time, dim: dim),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '${TartarianClock.trackLabel(time)} hour ${TartarianClock.hourNumber(time)}'
          '  ·  ${TartarianClock.slavicHour(time)}',
          style: TextStyle(
            color: ice,
            fontWeight: FontWeight.w700,
            fontSize: 14,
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
              onPressed: () => _showTartarianHelp(context, label),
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

void _showTartarianHelp(BuildContext context, Color label) {
  showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: OrluxColors.card,
        title: const Text('Reading the Tartarian clock'),
        content: SingleChildScrollView(
          child: Text(
            'This face follows the 17th-century Spasskaya clock in Moscow. '
            'The dial turns. The gold ray at the top stays still and points '
            'to the current hour.\n\n'
            'The 17 marks use Slavic hour letters: А 1, В 2, Г 3, Д 4, Е 5, '
            'and so on through ЗІ 17. The historical clock reset at sunrise '
            'and sunset. Orlux uses fixed hours: day from 06:00 to 23:00, '
            'night from 23:00 to 06:00. At the start of each stretch the '
            'dial returns to А. Night still shows all 17 marks, but only '
            'the first 7 hours are used.\n\n'
            'Example — 10:08: four hours have passed since 06:00, so the ray '
            'points to day hour 5, letter Е. The digital time beside this '
            'icon is the civil clock.',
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

class _TartarianPainter extends CustomPainter {
  _TartarianPainter({required this.time, required this.dim});

  final DateTime time;
  final bool dim;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    final sky = dim ? const Color(0xFF1A120C) : const Color(0xFF163A6B);
    final rim = dim ? const Color(0xFF8A5A28) : OrluxColors.aurora;
    final star = dim ? const Color(0xFFC47A4A) : const Color(0xFFE8EEF8);
    final mark = dim ? const Color(0xFFC47A4A) : OrluxColors.onInk;
    final sun = dim ? const Color(0xFFC47A4A) : OrluxColors.aurora;

    canvas.drawCircle(center, radius, Paint()..color = sky);
    canvas.drawCircle(
      center,
      radius - 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = rim,
    );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(TartarianClock.dialRotation(time));

    final starPaint = Paint()..color = star.withValues(alpha: 0.85);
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
    for (final spot in stars) {
      canvas.drawCircle(
        Offset(spot.dx * radius, spot.dy * radius),
        radius * 0.018,
        starPaint,
      );
    }

    for (var i = 0; i < TartarianClock.dayHours; i++) {
      final angle = -math.pi / 2 + i * (2 * math.pi / TartarianClock.dayHours);
      final outer = Offset(math.cos(angle), math.sin(angle)) * (radius * 0.90);
      final inner = Offset(math.cos(angle), math.sin(angle)) * (radius * 0.78);
      canvas.drawLine(
        inner,
        outer,
        Paint()
          ..color = mark.withValues(alpha: 0.7)
          ..strokeWidth = 2,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: TartarianClock.slavicHours[i],
          style: TextStyle(
            color: mark,
            fontSize: radius * 0.11,
            fontWeight: FontWeight.w800,
            fontFamily: 'Roboto',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final labelAt =
          Offset(math.cos(angle), math.sin(angle)) * (radius * 0.64);
      canvas.save();
      canvas.translate(labelAt.dx, labelAt.dy);
      canvas.rotate(-TartarianClock.dialRotation(time));
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }
    canvas.restore();

    final ray = Paint()
      ..color = sun
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(center.dx, center.dy - radius * 0.10),
      Offset(center.dx, center.dy - radius * 0.92),
      ray,
    );
    canvas.drawCircle(center, radius * 0.13, Paint()..color = sun);
    canvas.drawCircle(
      center,
      radius * 0.13,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = rim,
    );
  }

  @override
  bool shouldRepaint(covariant _TartarianPainter oldDelegate) {
    return oldDelegate.time != time || oldDelegate.dim != dim;
  }
}
