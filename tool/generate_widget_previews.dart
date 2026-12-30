import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orlux/theme.dart';
import 'package:orlux/widgets/analog_watch_face.dart';
import 'package:orlux/widgets/binary_cat_clock_face.dart';
import 'package:orlux/widgets/muertos_clock_face.dart';
import 'package:orlux/widgets/day_night_clock_face.dart';
import 'package:orlux/widgets/fibonacci_clock_face.dart';
import 'package:orlux/widgets/fixed_calendar_face.dart';
import 'package:orlux/widgets/sundial_clock_face.dart';
import 'package:orlux/widgets/tartarian_clock_face.dart';
import 'package:orlux/widgets/venice_clock_face.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('write watch-face widget preview images', (tester) async {
    await _loadRoboto();
    final local = DateTime(2026, 12, 29, 10, 8);
    final utc = DateTime.utc(2026, 12, 29, 15, 8);
    final faces = <String, Widget>{
      'hybrid': AnalogWatchFace(
        local: local,
        utc: utc,
        size: 220,
        showUtcHand: true,
      ),
      'analog': AnalogWatchFace(
        local: local,
        utc: utc,
        size: 220,
        showUtcHand: false,
      ),
      'dual': Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnalogWatchFace(
            local: local,
            utc: utc,
            size: 118,
            showUtcHand: false,
          ),
          const SizedBox(width: 8),
          AnalogWatchFace(
            local: utc,
            utc: utc,
            size: 118,
            showUtcHand: false,
          ),
        ],
      ),
      'fibonacci': FibonacciClockFace(time: local, size: 168),
      'tartarian': TartarianClockFace(time: local, size: 220),
      'sundial': SundialClockFace(time: local, size: 230),
      'daynight': DayNightClockFace(time: DateTime(2026, 6, 21, 10, 8), size: 220),
      'fixed': FixedCalendarFace(time: local, size: 230),
      'venice': VeniceClockFace(time: local, size: 220),
      'binarycat': BinaryCatClockFace(time: local, size: 230),
      'muertos': MuertosClockFace(time: local, size: 230),
    };

    final outDir = Directory('android/app/src/main/res/drawable-nodpi');
    outDir.createSync(recursive: true);

    for (final entry in faces.entries) {
      await _writePreview(
        tester,
        outDir,
        'orlux_preview_${entry.key}_2x2',
        _PreviewCard(face: entry.value, compact: true),
        const Size(360, 360),
      );
      await _writePreview(
        tester,
        outDir,
        'orlux_preview_${entry.key}_3x3',
        _PreviewCard(face: entry.value, compact: false),
        const Size(480, 480),
      );
    }
  });
}

Future<void> _writePreview(
  WidgetTester tester,
  Directory outDir,
  String name,
  Widget child,
  Size size,
) async {
  final key = GlobalKey();
  await tester.binding.setSurfaceSize(size);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: OrluxTheme.dark().copyWith(
        textTheme: OrluxTheme.dark().textTheme.apply(fontFamily: 'Roboto'),
      ),
      home: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: RepaintBoundary(
            key: key,
            child: SizedBox(width: size.width, height: size.height, child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('${outDir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Future<void> _loadRoboto() async {
  const root = r'C:\Users\0xRick\develop\flutter\bin\cache\artifacts\material_fonts';
  final loader = FontLoader('Roboto');
  for (final name in [
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
  ]) {
    final bytes = File('$root\\$name').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.face, required this.compact});

  final Widget face;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: OrluxColors.ink,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0x33E6C07B)),
      ),
      child: Padding(
        padding: EdgeInsets.all(compact ? 16 : 18),
        child: compact
            ? Center(child: FittedBox(child: face))
            : Column(
                children: [
                  Expanded(child: Center(child: FittedBox(child: face))),
                  const SizedBox(height: 6),
                  const Text(
                    '10:08',
                    style: TextStyle(
                      color: OrluxColors.onInk,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Roboto',
                    ),
                  ),
                  const Text(
                    'UTC  15:08',
                    style: TextStyle(
                      color: OrluxColors.aurora,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Roboto',
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
