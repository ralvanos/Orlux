import 'package:flutter/material.dart';

import '../models/clock_math.dart';
import '../models/fibonacci_clock.dart';
import '../theme.dart';

class FibonacciClockFace extends StatelessWidget {
  const FibonacciClockFace({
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
    final roles = FibonacciClock.rolesFor(time);
    final hoursColor = dim ? const Color(0xFFC45A3A) : const Color(0xFFE23B3B);
    final minutesColor = dim ? const Color(0xFF6A8A3A) : const Color(0xFF3CB371);
    final bothColor = dim ? const Color(0xFF3A6A9A) : const Color(0xFF3A7BD5);
    final idle = dim ? const Color(0xFFE8D8C8) : const Color(0xFFF7F5F0);
    final label = dim ? const Color(0xFFB85C3A) : OrluxColors.onInk;
    final idleLabel = dim ? const Color(0xFF3A281C) : OrluxColors.ink;

    Color colorFor(FibSquareRole role) => switch (role) {
          FibSquareRole.hours => hoursColor,
          FibSquareRole.minutes => minutesColor,
          FibSquareRole.both => bothColor,
          FibSquareRole.off => idle,
        };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size * 8 / 5,
          child: CustomPaint(
            painter: _FibonacciPainter(
              roles: roles,
              colorFor: colorFor,
              stroke: dim ? const Color(0xFF3A281C) : OrluxColors.card,
              labelColor: label,
              idleLabelColor: idleLabel,
            ),
          ),
        ),
        const SizedBox(height: 10),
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
              onPressed: () => _showFibonacciHelp(context, label),
              icon: Icon(
                Icons.info_outline,
                size: 18,
                color: label.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 12,
          alignment: WrapAlignment.center,
          children: [
            _LegendDot(color: hoursColor, label: 'Red hours'),
            _LegendDot(color: minutesColor, label: 'Green minutes ×5'),
            _LegendDot(color: bothColor, label: 'Blue both'),
            _LegendDot(color: idle, label: 'White ignored'),
          ],
        ),
      ],
    );
  }
}

void _showFibonacciHelp(BuildContext context, Color label) {
  showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: OrluxColors.card,
        scrollable: true,
        title: const Text('Reading the Fibonacci clock'),
        content: SingleChildScrollView(
          child: Text(
            'Red counts toward the hour. Green counts toward the minutes. '
            'Blue counts toward both. White is ignored.\n\n'
            'Hour = red + blue.\n'
            'Minutes = (green + blue) × 5.\n\n'
            'Example — 9:25: red 1 and 5, blue 3, green 2, and the other 1 white. '
            'Hour = 1 + 5 + 3 = 9. Minutes = (2 + 3) × 5 = 25.\n\n'
            'The squares change every 5 minutes and round down, so they can lag '
            'by up to almost 5 minutes. 8:43 still reads as 8:40. The digital '
            'time beside this icon is exact.',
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

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.55),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _FibonacciPainter extends CustomPainter {
  _FibonacciPainter({
    required this.roles,
    required this.colorFor,
    required this.stroke,
    required this.labelColor,
    required this.idleLabelColor,
  });

  final List<FibSquareRole> roles;
  final Color Function(FibSquareRole role) colorFor;
  final Color stroke;
  final Color labelColor;
  final Color idleLabelColor;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 5;
    // Packed 5-wide by 8-tall: 3 on the top-left, two 1s and a 2 on the
    // top-right, and the 5-square across the bottom.
    final squares = <(Rect, int)>[
      (Rect.fromLTWH(3 * unit, 0, unit, unit), 0),
      (Rect.fromLTWH(4 * unit, 0, unit, unit), 1),
      (Rect.fromLTWH(3 * unit, unit, 2 * unit, 2 * unit), 2),
      (Rect.fromLTWH(0, 0, 3 * unit, 3 * unit), 3),
      (Rect.fromLTWH(0, 3 * unit, 5 * unit, 5 * unit), 4),
    ];
    final fill = Paint()..style = PaintingStyle.fill;
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = stroke;
    for (final square in squares) {
      final rect = square.$1.deflate(2);
      fill.color = colorFor(roles[square.$2]);
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(8));
      canvas.drawRRect(rrect, fill);
      canvas.drawRRect(rrect, border);
      final value = FibonacciClock.values[square.$2];
      final tp = TextPainter(
        text: TextSpan(
          text: '$value',
          style: TextStyle(
            color: (roles[square.$2] == FibSquareRole.off
                    ? idleLabelColor
                    : labelColor)
                .withValues(alpha: 0.9),
            fontSize: unit * 0.42,
            fontWeight: FontWeight.w800,
            fontFamily: 'Roboto',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          rect.center.dx - tp.width / 2,
          rect.center.dy - tp.height / 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FibonacciPainter oldDelegate) {
    if (oldDelegate.stroke != stroke ||
        oldDelegate.labelColor != labelColor ||
        oldDelegate.idleLabelColor != idleLabelColor ||
        oldDelegate.roles.length != roles.length) {
      return true;
    }
    for (var i = 0; i < roles.length; i++) {
      if (oldDelegate.roles[i] != roles[i]) return true;
    }
    return false;
  }
}
