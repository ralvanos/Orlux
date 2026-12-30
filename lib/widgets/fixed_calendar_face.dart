import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/clock_math.dart';
import '../models/fixed_calendar.dart';
import '../theme.dart';

class FixedCalendarFace extends StatelessWidget {
  const FixedCalendarFace({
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
    final fixed = FixedCalendar.fromGregorian(time);
    final ice = dim ? const Color(0xFF8A5A28) : OrluxColors.ice;
    final label = dim ? const Color(0xFFB85C3A) : OrluxColors.onInk;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _FixedCalendarPainter(time: time, dim: dim),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          fixed.isIntercalary
              ? '${fixed.shortLabel}  ·  no weekday'
              : '${fixed.monthName} ${fixed.day}  ·  ${fixed.weekdayName}',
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
              tooltip: 'About the 13-month calendar',
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              onPressed: () => _showFixedCalendarHelp(context, label),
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

void _showFixedCalendarHelp(BuildContext context, Color label) {
  showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: OrluxColors.card,
        title: const Text('The 13-month calendar'),
        content: SingleChildScrollView(
          child: Text(
            'Moses Cotsworth proposed the International Fixed Calendar in '
            '1902. It has 13 months of 28 days, so every month starts on '
            'Sunday and every date keeps the same weekday every year. Sol '
            'sits between June and July. Year Day follows December 28. Leap '
            'Day follows June 28 in leap years. Those two extra days have no '
            'weekday.\n\n'
            'It was meant to make business dates, wages, and schedules '
            'regular. George Eastman used it at Kodak from 1928 to 1989. No '
            'country adopted it as the civil calendar, and Kodak later '
            'returned to the Gregorian calendar.\n\n'
            'The ring shows the 13 months. The grid is the current 28-day '
            'month. The digital time beside this icon is the civil clock.',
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

class _FixedCalendarPainter extends CustomPainter {
  _FixedCalendarPainter({required this.time, required this.dim});

  final DateTime time;
  final bool dim;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    final fixed = FixedCalendar.fromGregorian(time);
    final ink = dim ? const Color(0xFF1A100A) : const Color(0xFF0B1018);
    final rim = dim ? const Color(0xFF8A5A28) : const Color(0xFF2A3548);
    final mark = dim ? const Color(0xFFC47A4A) : OrluxColors.onInk;
    final accent = dim ? const Color(0xFFF0D59A) : OrluxColors.aurora;
    final ice = dim ? const Color(0xFF8A5A28) : OrluxColors.ice;

    canvas.drawCircle(center, radius, Paint()..color = ink);
    canvas.drawCircle(
      center,
      radius - 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = rim,
    );

    _paintMonthRing(canvas, center, radius, fixed, mark, accent);
    if (fixed.isIntercalary) {
      _paintIntercalary(canvas, center, radius, fixed, accent, ice);
    } else {
      _paintMonthGrid(canvas, center, radius, fixed, mark, accent, ice);
    }
    _paintYearDayLamps(canvas, center, radius, fixed, accent, ice);
  }

  void _paintMonthRing(
    Canvas canvas,
    Offset center,
    double radius,
    FixedDate fixed,
    Color mark,
    Color accent,
  ) {
    for (var i = 0; i < 13; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / 13;
      final active = !fixed.isIntercalary && i == fixed.monthIndex;
      final at = center + Offset(math.cos(angle), math.sin(angle)) * radius * 0.86;
      final tp = TextPainter(
        text: TextSpan(
          text: FixedCalendar.months[i].substring(0, 3).toUpperCase(),
          style: TextStyle(
            color: active ? accent : mark.withValues(alpha: 0.55),
            fontSize: radius * 0.055,
            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
            fontFamily: 'Roboto',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
    }
  }

  void _paintMonthGrid(
    Canvas canvas,
    Offset center,
    double radius,
    FixedDate fixed,
    Color mark,
    Color accent,
    Color ice,
  ) {
    final gridW = radius * 1.12;
    final gridH = radius * 0.78;
    final left = center.dx - gridW / 2;
    final top = center.dy - gridH / 2 - radius * 0.02;
    final cellW = gridW / 7;
    final cellH = gridH / 5;

    for (var i = 0; i < 7; i++) {
      _paintText(
        canvas,
        FixedCalendar.shortWeekdays[i],
        Offset(left + cellW * (i + 0.5), top + cellH * 0.35),
        TextStyle(
          color: ice,
          fontSize: radius * 0.055,
          fontWeight: FontWeight.w700,
          fontFamily: 'Roboto',
        ),
      );
    }

    for (var day = 1; day <= 28; day++) {
      final col = (day - 1) % 7;
      final row = (day - 1) ~/ 7;
      final at = Offset(
        left + cellW * (col + 0.5),
        top + cellH * (row + 1.25),
      );
      final today = day == fixed.day;
      if (today) {
        canvas.drawCircle(at, radius * 0.075, Paint()..color = accent);
      }
      _paintText(
        canvas,
        '$day',
        at,
        TextStyle(
          color: today
              ? (dim ? const Color(0xFF1A100A) : const Color(0xFF1A1408))
              : mark,
          fontSize: radius * 0.062,
          fontWeight: today ? FontWeight.w800 : FontWeight.w600,
          fontFamily: 'Roboto',
        ),
      );
    }
  }

  void _paintIntercalary(
    Canvas canvas,
    Offset center,
    double radius,
    FixedDate fixed,
    Color accent,
    Color ice,
  ) {
    _paintText(
      canvas,
      fixed.isYearDay ? 'YEAR DAY' : 'LEAP DAY',
      center + Offset(0, -radius * 0.04),
      TextStyle(
        color: accent,
        fontSize: radius * 0.11,
        fontWeight: FontWeight.w800,
        fontFamily: 'Roboto',
      ),
    );
    _paintText(
      canvas,
      fixed.isYearDay ? 'After December 28' : 'After June 28',
      center + Offset(0, radius * 0.10),
      TextStyle(
        color: ice,
        fontSize: radius * 0.055,
        fontWeight: FontWeight.w600,
        fontFamily: 'Roboto',
      ),
    );
  }

  void _paintYearDayLamps(
    Canvas canvas,
    Offset center,
    double radius,
    FixedDate fixed,
    Color accent,
    Color ice,
  ) {
    final leapOn = fixed.isLeapDay;
    final yearOn = fixed.isYearDay;
    _lamp(
      canvas,
      Offset(center.dx - radius * 0.22, center.dy + radius * 0.58),
      'LEAP',
      leapOn,
      accent,
      ice,
      radius,
    );
    _lamp(
      canvas,
      Offset(center.dx + radius * 0.22, center.dy + radius * 0.58),
      'YEAR',
      yearOn,
      accent,
      ice,
      radius,
    );
  }

  void _lamp(
    Canvas canvas,
    Offset at,
    String label,
    bool on,
    Color accent,
    Color ice,
    double radius,
  ) {
    canvas.drawCircle(
      at,
      radius * 0.035,
      Paint()..color = on ? accent : ice.withValues(alpha: 0.25),
    );
    _paintText(
      canvas,
      label,
      at + Offset(label == 'LEAP' ? -radius * 0.12 : radius * 0.12, 0),
      TextStyle(
        color: on ? accent : ice.withValues(alpha: 0.7),
        fontSize: radius * 0.042,
        fontWeight: FontWeight.w700,
        fontFamily: 'Roboto',
      ),
    );
  }

  void _paintText(Canvas canvas, String text, Offset center, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _FixedCalendarPainter oldDelegate) {
    return oldDelegate.time != time || oldDelegate.dim != dim;
  }
}
