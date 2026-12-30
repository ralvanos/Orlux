import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MuertosClockFace extends StatefulWidget {
  const MuertosClockFace({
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
  State<MuertosClockFace> createState() => _MuertosClockFaceState();
}

class _MuertosClockFaceState extends State<MuertosClockFace> {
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
      _decode('assets/muertos_face.jpg'),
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
        painter: MuertosPainter(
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

class MuertosPainter extends CustomPainter {
  MuertosPainter({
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

  static const _src = 1024.0;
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
  static const _digitTop = [
    60.0,
    68.0,
    60.0,
    60.0,
    75.0,
    60.0,
    60.0,
    60.0,
    60.0,
    60.0,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final origin = Offset((size.width - side) / 2, (size.height - side) / 2);
    final dest = origin & Size(side, side);
    final scale = side / _src;
    final image = art;
    if (image != null) {
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        dest,
        Paint()..filterQuality = FilterQuality.high,
      );
    }

    // Keep the ring and portrait pixels. Only the baked-in time and date are covered.
    final inset = 32 * scale;
    canvas.save();
    canvas.clipPath(
      Path()
        ..addOval(
          Rect.fromLTWH(
            dest.left + inset,
            dest.top + inset,
            dest.width - inset * 2,
            dest.height - inset * 2,
          ),
        ),
    );
    final black = Paint()..color = Colors.black;
    canvas.drawRect(
      Rect.fromLTWH(
        origin.dx + 220 * scale,
        origin.dy + 52 * scale,
        600 * scale,
        222 * scale,
      ),
      black,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        origin.dx + 145 * scale,
        origin.dy + 276 * scale,
        740 * scale,
        55 * scale,
      ),
      black,
    );
    canvas.restore();

    final glyphs = digits;
    final colonImage = colon;
    if (glyphs != null && colonImage != null) {
      _drawTime(canvas, origin, scale, glyphs, colonImage);
    }
    _drawDate(canvas, origin, scale);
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
    const glyphScale = 206 / 237;
    final widths = [
      for (final value in values) glyphs[value].width * glyphScale,
    ];
    var gapDigit = 36.0;
    var gapColon = 22.0;
    var total = widths.reduce((a, b) => a + b) +
        colonImage.width * glyphScale +
        gapDigit * 2 +
        gapColon * 2;
    const maxW = 516.0;
    if (total > maxW) {
      gapDigit = 14.0;
      gapColon = 12.0;
      total = widths.reduce((a, b) => a + b) +
          colonImage.width * glyphScale +
          gapDigit * 2 +
          gapColon * 2;
    }
    final fit = total > maxW ? maxW / total : 1.0;
    final drawScale = scale * glyphScale * fit;
    var x = origin.dx + (244 + (maxW - total * fit) / 2) * scale;
    final paint = Paint()..filterQuality = FilterQuality.high;

    void drawGlyph(ui.Image glyph, double top) {
      final w = glyph.width * drawScale;
      final h = glyph.height * drawScale;
      canvas.drawImageRect(
        glyph,
        Rect.fromLTWH(0, 0, glyph.width.toDouble(), glyph.height.toDouble()),
        Rect.fromLTWH(
          x,
          origin.dy + (163 + (top - 163) * fit) * scale,
          w,
          h,
        ),
        paint,
      );
      x += w;
    }

    drawGlyph(glyphs[values[0]], _digitTop[values[0]]);
    x += gapDigit * scale * fit;
    drawGlyph(glyphs[values[1]], _digitTop[values[1]]);
    x += gapColon * scale * fit;
    drawGlyph(colonImage, 101);
    x += gapColon * scale * fit;
    drawGlyph(glyphs[values[2]], _digitTop[values[2]]);
    x += gapDigit * scale * fit;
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
          fontSize: 60 * scale,
          fontWeight: FontWeight.w700,
          fontFamily: 'Roboto',
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final side = _src * scale;
    final dateX = origin.dx + (side - datePainter.width) / 2;
    final dateY = origin.dy + 274 * scale;
    datePainter.paint(canvas, Offset(dateX, dateY));

    final dash = Paint()
      ..color = Colors.white
      ..strokeWidth = 7 * scale
      ..strokeCap = StrokeCap.square;
    final midY = origin.dy + 292 * scale;
    final gap = 22 * scale;
    final leftOuter = origin.dx + 151 * scale;
    final rightOuter = origin.dx + 880 * scale;
    final leftInner = dateX - gap;
    final rightInner = dateX + datePainter.width + gap;
    if (leftInner - leftOuter > 20 * scale) {
      canvas.drawLine(Offset(leftOuter, midY), Offset(leftInner, midY), dash);
    }
    if (rightOuter - rightInner > 20 * scale) {
      canvas.drawLine(Offset(rightInner, midY), Offset(rightOuter, midY), dash);
    }
  }

  @override
  bool shouldRepaint(covariant MuertosPainter oldDelegate) {
    return oldDelegate.time != time ||
        oldDelegate.dim != dim ||
        oldDelegate.use24Hour != use24Hour ||
        oldDelegate.art != art ||
        oldDelegate.digits != digits ||
        oldDelegate.colon != colon;
  }
}
