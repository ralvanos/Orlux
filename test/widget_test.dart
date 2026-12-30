import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orlux/widgets/binary_cat_clock_face.dart';
import 'package:orlux/widgets/muertos_clock_face.dart';
import 'package:orlux/widgets/day_night_clock_face.dart';
import 'package:orlux/widgets/fibonacci_clock_face.dart';
import 'package:orlux/widgets/fixed_calendar_face.dart';
import 'package:orlux/widgets/sundial_clock_face.dart';
import 'package:orlux/widgets/tartarian_clock_face.dart';
import 'package:orlux/widgets/venice_clock_face.dart';

void main() {
  test('suite is wired', () {
    expect(true, isTrue);
  });

  testWidgets('sundial face paints the solar ring and next event', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SundialClockFace(
            time: DateTime(2026, 12, 29, 12, 0),
            size: 280,
          ),
        ),
      ),
    );
    expect(find.byType(SundialClockFace), findsOneWidget);
    expect(find.textContaining('Sunset in'), findsOneWidget);
    expect(find.textContaining('Day '), findsOneWidget);
  });

  testWidgets('day and night face shows Day at noon and Night after sunset',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DayNightClockFace(time: DateTime(2026, 6, 21, 12)),
        ),
      ),
    );
    expect(find.textContaining('Day'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DayNightClockFace(time: DateTime(2026, 12, 29, 21)),
        ),
      ),
    );
    expect(find.textContaining('Night'), findsOneWidget);
  });

  testWidgets('Fibonacci face explains how to read the colors', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FibonacciClockFace(time: DateTime(2026, 12, 29, 8, 43)),
        ),
      ),
    );
    expect(find.byIcon(Icons.info_outline), findsOneWidget);
    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();
    expect(find.text('Reading the Fibonacci clock'), findsOneWidget);
    expect(find.textContaining('Hour = 1 + 5 + 3 = 9'), findsOneWidget);
    expect(find.textContaining('Minutes = (2 + 3) × 5 = 25'), findsOneWidget);
    expect(find.textContaining('8:43 still reads as 8:40'), findsOneWidget);
  });

  testWidgets('13-month face shows the fixed date and weekday', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FixedCalendarFace(time: DateTime(2026, 12, 29, 21, 4)),
        ),
      ),
    );
    expect(find.textContaining('December 27'), findsOneWidget);
    expect(find.textContaining('Friday'), findsOneWidget);
  });

  testWidgets('Tartarian face explains how to read the dial', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TartarianClockFace(time: DateTime(2026, 12, 29, 10, 8)),
        ),
      ),
    );
    expect(find.byIcon(Icons.info_outline), findsOneWidget);
    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();
    expect(find.text('Reading the Tartarian clock'), findsOneWidget);
    expect(find.textContaining('day hour 5, letter Е'), findsOneWidget);
  });

  testWidgets('13-month face explains the calendar history', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FixedCalendarFace(time: DateTime(2026, 12, 29, 21, 4)),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();
    expect(find.text('The 13-month calendar'), findsOneWidget);
    expect(find.textContaining('1902'), findsOneWidget);
    expect(find.textContaining('1928 to 1989'), findsOneWidget);
  });

  testWidgets('Venice face shows Italian hour drums and reading help',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VeniceClockFace(time: DateTime(2026, 12, 29, 10, 8)),
        ),
      ),
    );
    expect(find.text('X'), findsWidgets);
    expect(find.text('05'), findsOneWidget);
    expect(find.textContaining('Italian'), findsOneWidget);
    expect(find.textContaining('Capricorn'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();
    expect(find.text('Reading the Venice clock'), findsOneWidget);
    expect(find.textContaining('ora Italica'), findsOneWidget);
    expect(find.textContaining('1858'), findsOneWidget);
  });

  testWidgets('Binary Cat face paints the date', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BinaryCatClockFace(time: DateTime(2026, 12, 29, 10, 47)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BinaryCatClockFace), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('Día de los Muertos face paints the clock art', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MuertosClockFace(time: DateTime(2026, 12, 29, 10, 47)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(MuertosClockFace), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
  });
}
