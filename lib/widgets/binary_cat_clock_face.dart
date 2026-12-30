import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BinaryCatClockFace extends StatefulWidget {
  const BinaryCatClockFace({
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
  State<BinaryCatClockFace> createState() => _BinaryCatClockFaceState();
}

class _BinaryCatClockFaceState extends State<BinaryCatClockFace> {
  ui.Image? _art;
  List<ui.Image>? _digits;
  ui.Image? _colon;

  @override
  void initState() {
    super.initState();
    _loadArt();
  }

  Future<ui.Image> _decode(String asset) async {
    final data = await rootBundle.load(asset);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  Future<void> _loadArt() async {
    final loaded = await Future.wait([
      _decode('assets/binary_cat_face.jpg'),
      for (var i = 0; i < 10; i++) _decode('assets/binary_cat_digits/$i.png'),
      _decode('assets/binary_cat_digits/colon.png'),
    ]);
    if (!mounted) return;
    setState(() {
      _art = loaded.first;
      _digits = loaded.sublist(1, 11);
      _colon = loaded.last;
    });
  }

  @override
  Widget build(BuildContext context) {
    final face = SizedBox(
      width: widget.size,
      height: widget.size,
      child: CustomPaint(
        painter: BinaryCatPainter(
          time: widget.time,
          dim: widget.dim,
          use24Hour: widget.use24Hour,
          art: _art,
          digits: _digits,
          colon: _colon,
        ),
      ),
    );
    if (!widget.dim) return face;
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        0.72, 0.28, 0.08, 0, 18,
        0.22, 0.48, 0.08, 0, 8,
        0.10, 0.16, 0.28, 0, 0,
        0, 0, 0, 1, 0,
      ]),
      child: face,
    );
  }
}

class BinaryCatPainter extends CustomPainter {
  BinaryCatPainter({
    required this.time,
    required this.dim,
    required this.use24Hour,
    required this.art,
    required this.digits,
    required this.colon,
  });

  final DateTime time;
  final bool dim;
  final bool use24Hour;
  final ui.Image? art;
  final List<ui.Image>? digits;
  final ui.Image? colon;

  static const _src = 1254.0;
  static const _weekdays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
  static const _months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];

  // Vertical placement of each extracted glyph on the 1254 source image.
  static const _digitTop = [134.0, 143.0, 134.0, 134.0, 143.0, 134.0, 134.0, 134.0, 134.0, 134.0];

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final origin = Offset((size.width - side) / 2, (size.height - side) / 2);
    final dest = origin & Size(side, side);
    final scale = side / _src;
    canvas.save();
    canvas.clipPath(Path()..addOval(dest));

    final image = art;
    if (image != null) {
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        dest,
        Paint()..filterQuality = FilterQuality.high,
      );
    }

    final black = Paint()..color = Colors.black;
    canvas.drawRect(
      Rect.fromLTWH(
        origin.dx + 300 * scale,
        origin.dy + 130 * scale,
        690 * scale,
        246 * scale,
      ),
      black,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        origin.dx + 220 * scale,
        origin.dy + 392 * scale,
        814 * scale,
        72 * scale,
      ),
      black,
    );

    final glyphs = digits;
    final colonImage = colon;
    if (glyphs != null && colonImage != null) {
      _drawTime(canvas, origin, scale, glyphs, colonImage);
    }
    _drawDate(canvas, origin, scale);
    canvas.restore();
  }

  void _drawTime(
    Canvas canvas,
    Offset origin,
    double scale,
    List<ui.Image> glyphs,
    ui.Image colonImage,
  ) {
    final hour = use24Hour
        ? time.hour
        : (time.hour % 12 == 0 ? 12 : time.hour % 12);
    final values = [
      hour ~/ 10,
      hour % 10,
      time.minute ~/ 10,
      time.minute % 10,
    ];
    final widths = [for (final value in values) glyphs[value].width.toDouble()];
    var gapDigit = 40.0;
    var gapColon = 36.0;
    var total = widths.reduce((a, b) => a + b) +
        colonImage.width +
        gapDigit * 2 +
        gapColon * 2;
    const maxW = 730.0;
    if (total > maxW) {
      gapDigit = 16.0;
      gapColon = 14.0;
      total = widths.reduce((a, b) => a + b) +
          colonImage.width +
          gapDigit * 2 +
          gapColon * 2;
    }
    final fit = total > maxW ? maxW / total : 1.0;
    final drawScale = scale * fit;
    var x = origin.dx + (_src * scale - total * drawScale) / 2;
    final paint = Paint()..filterQuality = FilterQuality.high;

    void drawGlyph(ui.Image glyph, double top) {
      final w = glyph.width * drawScale;
      final h = glyph.height * drawScale;
      canvas.drawImageRect(
        glyph,
        Rect.fromLTWH(0, 0, glyph.width.toDouble(), glyph.height.toDouble()),
        Rect.fromLTWH(
          x,
          origin.dy + (252 + (top - 252) * fit) * scale,
          w,
          h,
        ),
        paint,
      );
      x += w;
    }

    drawGlyph(glyphs[values[0]], _digitTop[values[0]]);
    x += gapDigit * drawScale;
    drawGlyph(glyphs[values[1]], _digitTop[values[1]]);
    x += gapColon * drawScale;
    drawGlyph(colonImage, 180);
    x += gapColon * drawScale;
    drawGlyph(glyphs[values[2]], _digitTop[values[2]]);
    x += gapDigit * drawScale;
    drawGlyph(glyphs[values[3]], _digitTop[values[3]]);
  }

  void _drawDate(Canvas canvas, Offset origin, double scale) {
    final date =
        '${_weekdays[time.weekday - 1]}, ${_months[time.month - 1]} ${time.day}';
    final datePainter = TextPainter(
      text: TextSpan(
        text: date,
        style: TextStyle(
          color: Colors.white,
          fontSize: 64 * scale,
          fontWeight: FontWeight.w700,
          fontFamily: 'Roboto',
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final side = _src * scale;
    final dateX = origin.dx + (side - datePainter.width) / 2;
    final dateY = origin.dy + 398 * scale;
    datePainter.paint(canvas, Offset(dateX, dateY));

    final dash = Paint()
      ..color = Colors.white
      ..strokeWidth = 6 * scale
      ..strokeCap = StrokeCap.round;
    final midY = origin.dy + 420.5 * scale;
    final gap = 28 * scale;
    final leftOuter = origin.dx + 235 * scale;
    final rightOuter = origin.dx + 1018 * scale;
    final leftInner = dateX - gap;
    final rightInner = dateX + datePainter.width + gap;
    if (leftInner - leftOuter > 24 * scale) {
      canvas.drawLine(Offset(leftOuter, midY), Offset(leftInner, midY), dash);
    }
    if (rightOuter - rightInner > 24 * scale) {
      canvas.drawLine(Offset(rightInner, midY), Offset(rightOuter, midY), dash);
    }
  }

  @override
  bool shouldRepaint(covariant BinaryCatPainter oldDelegate) {
    return oldDelegate.time != time ||
        oldDelegate.dim != dim ||
        oldDelegate.use24Hour != use24Hour ||
        oldDelegate.art != art ||
        oldDelegate.digits != digits ||
        oldDelegate.colon != colon;
  }
}
