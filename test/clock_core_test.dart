import 'package:flutter_test/flutter_test.dart';
import 'package:orlux/models/clock_alarm.dart';
import 'package:orlux/models/clock_math.dart';
import 'package:orlux/models/clock_settings.dart';
import 'package:orlux/models/clock_timer.dart';
import 'package:orlux/models/federal_holidays.dart';
import 'package:orlux/models/fibonacci_clock.dart';
import 'package:orlux/models/fixed_calendar.dart';
import 'package:orlux/models/sundial_clock.dart';
import 'package:orlux/models/tartarian_clock.dart';
import 'package:orlux/models/venice_clock.dart';
import 'package:orlux/models/sleep_night.dart';
import 'package:orlux/services/auto_lock_policy.dart';
import 'package:orlux/services/clock_storage.dart';
import 'package:orlux/services/export_crypto.dart';

void main() {
  test('timer and alarm keep a per-item sound id', () {
    final timer = ClockTimer(
      id: 't',
      name: 'A',
      kind: TimerKind.stopwatch,
      soundId: 'bell',
    );
    expect(ClockTimer.fromJson(timer.toJson()).soundId, 'bell');
    final alarm = ClockAlarm(
      id: 'a',
      label: 'x',
      hour: 7,
      minute: 0,
      soundId: 'pulse',
    );
    expect(ClockAlarm.fromJson(alarm.toJson()).soundId, 'pulse');
    expect(ClockAlarm.fromJson(alarm.toJson()).skipFederalHolidays, isFalse);
    expect(
      ClockAlarm.fromJson(
        alarm.copyWith(skipFederalHolidays: true).toJson(),
      ).skipFederalHolidays,
      isTrue,
    );
  });

  test('formatElapsed pads minutes and centiseconds', () {
    expect(ClockMath.formatElapsed(65020), '01:05.02');
  });

  test('formatClock 12-hour uses AM and PM', () {
    expect(
      ClockMath.formatClock(DateTime(2026, 1, 1, 0, 5, 9), use24Hour: false),
      '12:05:09 AM',
    );
    expect(
      ClockMath.formatHm(DateTime(2026, 1, 1, 15, 4), use24Hour: false),
      '3:04 PM',
    );
    expect(
      ClockMath.formatHourMinute(7, 0, use24Hour: true),
      '07:00',
    );
  });

  test('night dim auto follows 9pm to 7am', () {
    const auto = ClockSettings(
      timezone: 'UTC',
      displayMode: DisplayMode.hybrid,
      haptics: true,
      sound: true,
      keepAwake: true,
      autoLockTimeoutSeconds: 0,
      alertSoundId: 'chime',
      use24Hour: true,
      showUtc: true,
      nightDimMode: NightDimMode.auto,
    );
    expect(auto.nightDimActive(DateTime(2026, 9, 22, 21, 0)), isTrue);
    expect(auto.nightDimActive(DateTime(2026, 9, 22, 6, 59)), isTrue);
    expect(auto.nightDimActive(DateTime(2026, 9, 22, 7, 0)), isFalse);
    expect(auto.nightDimActive(DateTime(2026, 9, 22, 12)), isFalse);
    const always = ClockSettings(
      timezone: 'UTC',
      displayMode: DisplayMode.hybrid,
      haptics: true,
      sound: true,
      keepAwake: true,
      autoLockTimeoutSeconds: 0,
      alertSoundId: 'chime',
      use24Hour: true,
      showUtc: true,
      nightDimMode: NightDimMode.always,
    );
    expect(always.nightDimActive(DateTime(2026, 9, 22, 12)), isTrue);
  });

  test('skip date moves a repeating alarm to the following day', () {
    final alarm = ClockAlarm(
      id: 'a',
      label: 'x',
      hour: 7,
      minute: 0,
      days: [DateTime.tuesday],
      skipDate: '2026-09-22',
    );
    final next = ClockMath.nextAlarmAt(
      alarm,
      now: DateTime(2026, 9, 21, 20),
    );
    expect(next, DateTime(2026, 9, 29, 7));
  });

  test('sleep stats average last nights', () {
    final stats = SleepStats(
      nights: [
        SleepNight(
          dateKey: '2026-09-20',
          minutes: 480,
          bedtimeMs: 1,
          wakeMs: 2,
        ),
        SleepNight(
          dateKey: '2026-09-21',
          minutes: 360,
          bedtimeMs: 1,
          wakeMs: 2,
        ),
      ],
    );
    expect(stats.averageHours, closeTo(7.0, 0.01));
    expect(stats.latest!.hours, 6);
    expect(stats.latest!.shortLabel, 'Sep 21');
    expect(stats.last7, hasLength(2));
    expect(stats.chronological.first.dateKey, '2026-09-20');
  });

  test('sleep list keeps a week while the chart keeps every night', () {
    final nights = [
      for (var day = 1; day <= 10; day++)
        SleepNight(
          dateKey: '2026-09-${day.toString().padLeft(2, '0')}',
          minutes: 400,
          bedtimeMs: 1,
          wakeMs: 2,
        ),
    ];
    final stats = SleepStats(nights: nights.reversed.toList());
    expect(stats.chronological, hasLength(10));
    expect(stats.chronological.first.dateKey, '2026-09-01');
    expect(stats.last7, hasLength(7));
    expect(stats.last7.first.dateKey, '2026-09-04');
    expect(stats.last7.last.dateKey, '2026-09-10');
  });

  test('formatHms uses hours minutes and seconds', () {
    expect(ClockMath.formatHms(const Duration(hours: 1, minutes: 2, seconds: 3)), '1h 02m 03s');
    expect(ClockMath.formatHms(const Duration(seconds: 9)), '9s');
  });

  test('stopwatch elapsed includes runningSince', () {
    final start = DateTime(2026, 9, 15, 12, 0, 0);
    final timer = ClockTimer(
      id: 't',
      name: 'A',
      kind: TimerKind.stopwatch,
      accumulatedMs: 1000,
      runningSince: start,
    );
    expect(
      timer.elapsedMs(start.add(const Duration(seconds: 2))),
      3000,
    );
  });

  test('delayed start promotes once delayUntil passes', () {
    final until = DateTime(2026, 9, 15, 12, 0, 5);
    final timer = ClockTimer(
      id: 'd',
      name: 'D',
      kind: TimerKind.stopwatch,
      delaySeconds: 5,
      delayUntil: until,
      alertOnDelayEnd: true,
    );
    expect(timer.isDelaying(DateTime(2026, 9, 15, 12, 0, 2)), isTrue);
    expect(timer.promoteDelay(DateTime(2026, 9, 15, 12, 0, 2)), isNull);
    final started = timer.promoteDelay(DateTime(2026, 9, 15, 12, 0, 6));
    expect(started, isNotNull);
    expect(started!.isRunning, isTrue);
    expect(started.delayUntil, isNull);
  });

  test('timer and alarm keep a per-item sound id', () {
    final timer = ClockTimer(
      id: 't',
      name: 'A',
      kind: TimerKind.countdown,
      durationMs: 1000,
      soundId: 'bell',
    );
    expect(ClockTimer.fromJson(timer.toJson()).soundId, 'bell');
    final alarm = ClockAlarm(
      id: 'a',
      label: 'x',
      hour: 7,
      minute: 0,
      soundId: 'pulse',
    );
    expect(ClockAlarm.fromJson(alarm.toJson()).soundId, 'pulse');
    expect(timer.copyWith(clearSound: true).soundId, isNull);
  });

  test('idle countdown shows the set duration, not zero', () {
    final timer = ClockTimer(
      id: 'c',
      name: 'Tea',
      kind: TimerKind.countdown,
      durationMs: 5 * 60 * 1000,
    );
    expect(timer.displayMs(), 5 * 60 * 1000);
    expect(timer.progress(), 0);
    expect(ClockMath.formatElapsed(timer.displayMs()), '05:00.00');
  });

  test('finished countdown still displays the set duration', () {
    final timer = ClockTimer(
      id: 'c',
      name: 'Tea',
      kind: TimerKind.countdown,
      durationMs: 60000,
      accumulatedMs: 60000,
    );
    expect(timer.isFinished, isTrue);
    expect(timer.remainingMs(), 0);
    expect(timer.displayMs(), 60000);
    expect(timer.progress(), 1);
  });

  test('running countdown displays remaining and fills the ring', () {
    final start = DateTime(2026, 9, 15, 12, 0, 0);
    final timer = ClockTimer(
      id: 'c',
      name: 'Tea',
      kind: TimerKind.countdown,
      durationMs: 10000,
      runningSince: start,
    );
    final now = start.add(const Duration(seconds: 4));
    expect(timer.displayMs(now), 6000);
    expect(timer.progress(now), closeTo(0.4, 0.001));
  });

  test('next one-shot alarm rolls to tomorrow if time passed', () {
    final alarm = ClockAlarm(id: 'a', label: 'x', hour: 7, minute: 0);
    final now = DateTime(2026, 9, 15, 8, 0);
    final next = ClockMath.nextAlarmAt(alarm, now: now);
    expect(next, DateTime(2026, 9, 16, 7, 0));
  });

  test('repeating alarm picks the next matching weekday', () {
    final alarm = ClockAlarm(
      id: 'a',
      label: 'x',
      hour: 6,
      minute: 30,
      days: [DateTime.wednesday],
    );
    final tuesday = DateTime(2026, 9, 15, 12); // Tuesday
    final next = ClockMath.nextAlarmAt(alarm, now: tuesday);
    expect(next.weekday, DateTime.wednesday);
    expect(next.hour, 6);
    expect(next.minute, 30);
  });

  test('US federal holidays include observed Independence Day 2026', () {
    expect(FederalHolidays.isHoliday(DateTime(2026, 7, 3)), isTrue);
    expect(FederalHolidays.isHoliday(DateTime(2026, 7, 4)), isFalse);
    expect(FederalHolidays.isHoliday(DateTime(2026, 11, 26)), isTrue);
    expect(FederalHolidays.isHoliday(DateTime(2026, 1, 19)), isTrue);
  });

  test('nextAtHourMinute rolls to tomorrow after the hour has passed', () {
    expect(
      ClockMath.nextAtHourMinute(
        22,
        30,
        now: DateTime(2026, 9, 22, 21, 0),
      ),
      DateTime(2026, 9, 22, 22, 30),
    );
    expect(
      ClockMath.nextAtHourMinute(
        22,
        30,
        now: DateTime(2026, 9, 22, 22, 30),
      ),
      DateTime(2026, 9, 23, 22, 30),
    );
  });

  test('sleep night meetsGoal allows a small slack', () {
    const night = SleepNight(
      dateKey: '2026-09-22',
      minutes: 446,
      bedtimeMs: 0,
      wakeMs: 1,
    );
    expect(night.meetsGoal(7.5), isTrue);
    expect(night.meetsGoal(8), isFalse);
  });

  test('holiday skip moves a morning alarm to the next business day', () {
    final alarm = ClockAlarm(
      id: 'a',
      label: 'x',
      hour: 7,
      minute: 0,
      skipFederalHolidays: true,
    );
    final next = ClockMath.nextAlarmAt(
      alarm,
      now: DateTime(2026, 7, 3, 6),
    );
    expect(next, DateTime(2026, 7, 6, 7));
  });

  test('holiday skip for a Monday-only alarm fires Tuesday', () {
    final alarm = ClockAlarm(
      id: 'a',
      label: 'x',
      hour: 7,
      minute: 0,
      days: [DateTime.monday],
      skipFederalHolidays: true,
    );
    final next = ClockMath.nextAlarmAt(
      alarm,
      now: DateTime(2026, 1, 18, 12),
    );
    expect(next, DateTime(2026, 1, 20, 7));
  });

  test('alarm set confirmation matches Google Clock phrasing', () {
    expect(
      ClockMath.formatAlarmSetIn(const Duration(seconds: 20)),
      'Alarm set for less than 1 minute from now',
    );
    expect(
      ClockMath.formatAlarmSetIn(const Duration(minutes: 5)),
      'Alarm set for 5 minutes from now',
    );
    expect(
      ClockMath.formatAlarmSetIn(const Duration(hours: 1)),
      'Alarm set for 1 hour from now',
    );
    expect(
      ClockMath.formatAlarmSetIn(const Duration(hours: 2, minutes: 15)),
      'Alarm set for 2 hours and 15 minutes from now',
    );
    expect(
      ClockMath.formatAlarmSetIn(const Duration(days: 1, hours: 2, minutes: 3)),
      'Alarm set for 1 day, 2 hours and 3 minutes from now',
    );
  });

  test('UTC-off faces drop analog-plus-UTC dual and stacked', () {
    expect(DisplayMode.analog.withoutUtc, DisplayMode.analogLocal);
    expect(DisplayMode.dual.withoutUtc, DisplayMode.analogLocal);
    expect(DisplayMode.stacked.withoutUtc, DisplayMode.digital);
    expect(DisplayMode.hybrid.withoutUtc, DisplayMode.hybrid);
    expect(
      DisplayModeLabel.availableFaces(showUtc: false),
      [
        DisplayMode.hybrid,
        DisplayMode.analogLocal,
        DisplayMode.digital,
        DisplayMode.fibonacci,
        DisplayMode.tartarian,
        DisplayMode.sundial,
        DisplayMode.daynight,
        DisplayMode.fixed,
        DisplayMode.venice,
        DisplayMode.binarycat,
        DisplayMode.muertos,
      ],
    );
    expect(DisplayMode.fibonacci.withoutUtc, DisplayMode.fibonacci);
    expect(DisplayMode.tartarian.withoutUtc, DisplayMode.tartarian);
    expect(DisplayMode.sundial.withoutUtc, DisplayMode.sundial);
    expect(DisplayMode.daynight.withoutUtc, DisplayMode.daynight);
    expect(DisplayMode.fixed.withoutUtc, DisplayMode.fixed);
    expect(DisplayMode.venice.withoutUtc, DisplayMode.venice);
    expect(DisplayMode.binarycat.withoutUtc, DisplayMode.binarycat);
    expect(DisplayMode.muertos.withoutUtc, DisplayMode.muertos);
  });

  test('sundial sun is up at noon and moon phase stays in range', () {
    expect(SundialClock.sunIsUp(DateTime(2026, 10, 8, 12)), isTrue);
    expect(SundialClock.sunDayProgress(DateTime(2026, 10, 8, 12)), closeTo(0.5, 0.08));
    expect(SundialClock.sunIsUp(DateTime(2026, 10, 8, 22)), isFalse);
    final phase = SundialClock.moonPhase(DateTime.utc(2026, 10, 8));
    expect(phase, inInclusiveRange(0, 1));
    expect(SundialClock.moonPhaseLabel(0.5), 'Full moon');
  });

  test('sundial daylight is longer near the June solstice than December', () {
    final june = SundialClock.daylightHours(DateTime(2026, 6, 21, 12));
    final december = SundialClock.daylightHours(DateTime(2026, 12, 21, 12));
    expect(june, greaterThan(december + 3));
    expect(SundialClock.solarDay(DateTime(2026, 6, 21)).sunrise, lessThan(6));
    expect(SundialClock.solarDay(DateTime(2026, 12, 21)).sunset, lessThan(17.5));
    expect(SundialClock.angleForHour(12), closeTo(4.7124, 0.001));
    expect(SundialClock.nextSolarEvent(DateTime(2026, 10, 8, 12)).label, 'Sunset');
    expect(SundialClock.nextSolarEvent(DateTime(2026, 10, 8, 22)).label, 'Dawn');
  });

  test('day and night follow the seasonal sunrise and sunset', () {
    expect(SundialClock.sunIsUp(DateTime(2026, 6, 21, 5, 30)), isTrue);
    expect(SundialClock.sunIsUp(DateTime(2026, 12, 21, 5, 30)), isFalse);
    expect(SundialClock.sunIsUp(DateTime(2026, 12, 29, 21)), isFalse);
  });

  test('International Fixed Calendar keeps 28-day months and intercalary days', () {
    final jan1 = FixedCalendar.fromGregorian(DateTime(2026, 1, 1));
    expect(jan1.monthName, 'January');
    expect(jan1.day, 1);
    expect(jan1.weekdayName, 'Sunday');

    final sol1 = FixedCalendar.fromGregorian(DateTime(2026, 6, 18));
    expect(sol1.monthName, 'Sol');
    expect(sol1.day, 1);
    expect(sol1.weekdayName, 'Sunday');

    final yearDay = FixedCalendar.fromGregorian(DateTime(2026, 12, 31));
    expect(yearDay.isYearDay, isTrue);
    expect(yearDay.weekdayName, 'No weekday');

    final leapDay = FixedCalendar.fromGregorian(DateTime(2024, 6, 17));
    expect(leapDay.isLeapDay, isTrue);
    final afterLeap = FixedCalendar.fromGregorian(DateTime(2024, 6, 18));
    expect(afterLeap.monthName, 'Sol');
    expect(afterLeap.day, 1);
    expect(FixedCalendar.fromGregorian(DateTime(2024, 12, 31)).isYearDay, isTrue);
    expect(FixedCalendar.format(DateTime(2026, 12, 4)), 'December 2  ·  Monday');
    expect(FixedCalendar.format(DateTime(2026, 12, 29)), 'December 27  ·  Friday');
  });

  test('Tartarian clock uses 17 day hours and 7 night hours', () {
    expect(TartarianClock.isDay(DateTime(2026, 10, 8, 6)), isTrue);
    expect(TartarianClock.hourNumber(DateTime(2026, 10, 8, 6)), 1);
    expect(TartarianClock.slavicHour(DateTime(2026, 10, 8, 6)), 'А');
    expect(TartarianClock.hourNumber(DateTime(2026, 10, 8, 12, 30)), 7);
    expect(TartarianClock.hourNumber(DateTime(2026, 10, 8, 22, 59)), 17);
    expect(TartarianClock.slavicHour(DateTime(2026, 10, 8, 22)), 'ЗІ');
    expect(TartarianClock.isDay(DateTime(2026, 10, 8, 23)), isFalse);
    expect(TartarianClock.hourNumber(DateTime(2026, 10, 8, 23)), 1);
    expect(TartarianClock.hourNumber(DateTime(2026, 10, 9, 5, 59)), 7);
    expect(TartarianClock.trackLabel(DateTime(2026, 10, 9, 5)), 'Night');
  });

  test('Venice clock counts Italian hours from sunset', () {
    final sunset = VeniceClock.sunsetHour(DateTime(2026, 12, 29));
    expect(sunset, lessThan(17.2));
    expect(sunset, greaterThan(16.0));
    final afterSunset = DateTime(2026, 12, 29).add(
      Duration(minutes: (sunset * 60).round() + 10),
    );
    expect(VeniceClock.italianHour(afterSunset), 24);
    expect(VeniceClock.romanItalianHour(afterSunset), 'XXIV');
    expect(VeniceClock.italianHour(DateTime(2026, 12, 29, 10, 8)), greaterThan(12));
    expect(VeniceClock.zodiacSign(DateTime(2026, 1, 5)), 'Capricorn');
    expect(VeniceClock.panelHourRoman(DateTime(2026, 12, 29, 10, 8)), 'X');
    expect(VeniceClock.panelMinuteLabel(DateTime(2026, 12, 29, 10, 8)), '05');
    expect(VeniceClock.panelMinuteLabel(DateTime(2026, 12, 29, 10, 0)), '00');
    expect(VeniceClock.panelHourRoman(DateTime(2026, 12, 29, 0, 8)), 'XII');
  });

  test('epoch seconds are Unix UTC', () {
    expect(
      ClockMath.epochSeconds(DateTime.utc(2026, 10, 8, 0, 0, 0)),
      1791417600,
    );
  });


  test('auto-lock immediate on pause', () {
    expect(AutoLockPolicy.lockImmediatelyOnPause(0), isTrue);
    expect(AutoLockPolicy.lockImmediatelyOnPause(30), isFalse);
  });

  test('a gap between sleep stretches is not counted', () {
    final wakeDay = DateTime(2026, 10, 8);
    final first = SleepSpan.onWakeDay(
      wakeDay: wakeDay,
      startHour: 23,
      startMinute: 0,
      endHour: 2,
      endMinute: 0,
    );
    final second = SleepSpan.onWakeDay(
      wakeDay: wakeDay,
      startHour: 5,
      startMinute: 0,
      endHour: 7,
      endMinute: 30,
    );
    expect(first, isNotNull);
    expect(second, isNotNull);
    expect(
      DateTime.fromMillisecondsSinceEpoch(first!.startMs),
      DateTime(2026, 10, 7, 23),
    );
    expect(
      DateTime.fromMillisecondsSinceEpoch(first.endMs),
      DateTime(2026, 10, 8, 2),
    );
    expect(
      DateTime.fromMillisecondsSinceEpoch(second!.startMs),
      DateTime(2026, 10, 8, 5),
    );
    final night = SleepNight.fromSpans(
      dateKey: '2026-10-08',
      spans: [first, second],
      skipped: true,
    );
    expect(night.minutes, 5 * 60 + 30);
    expect(night.hours, closeTo(5.5, 0.01));
    expect(night.spans, hasLength(2));
    expect(night.skipped, isTrue);
    final restored = SleepNight.fromJson(night.toJson());
    expect(restored.minutes, night.minutes);
    expect(restored.spans, hasLength(2));
    expect(restored.resolvedSpans.first.startMs, first.startMs);
  });

  test('bedtime after midnight stays on the wake morning', () {
    final span = SleepSpan.onWakeDay(
      wakeDay: DateTime(2026, 10, 8),
      startHour: 1,
      startMinute: 15,
      endHour: 7,
      endMinute: 0,
    );
    expect(
      DateTime.fromMillisecondsSinceEpoch(span!.startMs),
      DateTime(2026, 10, 8, 1, 15),
    );
    expect(span.minutes, 5 * 60 + 45);
    expect(
      SleepSpan.onWakeDay(
        wakeDay: DateTime(2026, 10, 8),
        startHour: 7,
        startMinute: 0,
        endHour: 7,
        endMinute: 0,
      ),
      isNull,
    );
  });

  test('overlapping sleep stretches combine instead of double counting', () {
    final merged = SleepSpan.merge([
      SleepSpan(startMs: 50 * 60000, endMs: 120 * 60000),
      SleepSpan(startMs: 0, endMs: 80 * 60000),
    ]);
    expect(merged, hasLength(1));
    expect(merged.first.minutes, 120);
  });

  test('older sleep logs without stretches still use bedtime and wake', () {
    final night = SleepNight.fromJson({
      'dateKey': '2026-10-08',
      'minutes': 90,
      'bedtimeMs': 1000,
      'wakeMs': 1000 + 90 * 60000,
      'skipped': true,
    });
    expect(night.spans, isEmpty);
    expect(night.resolvedSpans, hasLength(1));
    expect(night.resolvedSpans.first.minutes, 90);
    expect(night.skipped, isTrue);
  });

  test('I’m up turns off every alarm still due today', () {
    final now = DateTime(2026, 10, 8, 6);
    final sleep = ClockAlarm(
      id: 'sleep',
      label: 'Morning',
      hour: 7,
      minute: 0,
      trackSleep: true,
    );
    final afternoon = ClockAlarm(
      id: 'later',
      label: 'Afternoon',
      hour: 15,
      minute: 0,
    );
    final alreadyPassed = ClockAlarm(
      id: 'early',
      label: 'Early',
      hour: 5,
      minute: 0,
    );
    final silenced = ClockMath.alarmsSilencedByWake(
      [afternoon, alreadyPassed, sleep],
      nowFor: (_) => now,
    );
    expect(silenced.map((alarm) => alarm.id), ['sleep', 'later']);
  });

  test('I’m up turns off every alarm still set for today', () {
    final now = DateTime(2026, 10, 8, 6);
    final seven = ClockAlarm(id: '7', label: 'A', hour: 7, minute: 30);
    final nine = ClockAlarm(id: '9', label: 'B', hour: 9, minute: 0);
    final silenced = ClockMath.alarmsSilencedByWake(
      [nine, seven],
      nowFor: (_) => now,
    );
    expect(silenced.map((alarm) => alarm.id), ['7', '9']);
    expect(
      ClockMath.alarmsSilencedByWake(
        [seven],
        nowFor: (_) => now,
        exceptId: '7',
      ),
      isEmpty,
    );
  });

  test('sleep tracking caps at 24 hours from the marked bedtime', () {
    final bedtime = DateTime(2026, 10, 7, 23);
    expect(
      SleepMath.cappedMinutes(bedtime, DateTime(2026, 10, 8, 7)),
      8 * 60,
    );
    expect(
      SleepMath.cappedMinutes(bedtime, DateTime(2026, 10, 9, 1)),
      SleepMath.maxMinutes,
    );
    expect(SleepMath.olderThanDay(bedtime, DateTime(2026, 10, 9, 0)), isTrue);
    expect(
      SleepMath.cappedWake(bedtime, DateTime(2026, 10, 9, 1)),
      DateTime(2026, 10, 8, 23),
    );
  });

  test('Fibonacci clock sums hours and five-minute units', () {
    final roles = FibonacciClock.rolesFor(DateTime(2026, 10, 8, 3, 25));
    expect(FibonacciClock.sumFor(roles, FibSquareRole.hours), 3);
    expect(FibonacciClock.sumFor(roles, FibSquareRole.minutes), 5);
    final noon = FibonacciClock.rolesFor(DateTime(2026, 10, 8, 12, 0));
    expect(FibonacciClock.sumFor(noon, FibSquareRole.hours), 12);
    expect(FibonacciClock.sumFor(noon, FibSquareRole.minutes), 0);
    final midnight = FibonacciClock.rolesFor(DateTime(2026, 10, 8, 0, 5));
    expect(FibonacciClock.hourValue(DateTime(2026, 10, 8, 0, 5)), 12);
    expect(FibonacciClock.sumFor(midnight, FibSquareRole.hours), 12);
    expect(FibonacciClock.sumFor(midnight, FibSquareRole.minutes), 1);
    final nineTwentyFive = FibonacciClock.rolesFor(DateTime(2026, 10, 8, 9, 25));
    expect(FibonacciClock.sumFor(nineTwentyFive, FibSquareRole.hours), 9);
    expect(FibonacciClock.sumFor(nineTwentyFive, FibSquareRole.minutes), 5);
    final eightFortyThree = FibonacciClock.rolesFor(DateTime(2026, 10, 8, 8, 43));
    expect(FibonacciClock.sumFor(eightFortyThree, FibSquareRole.hours), 8);
    expect(FibonacciClock.sumFor(eightFortyThree, FibSquareRole.minutes), 8);
    for (var hour = 0; hour < 24; hour++) {
      for (var minute = 0; minute < 60; minute++) {
        final time = DateTime(2026, 10, 8, hour, minute);
        final painted = FibonacciClock.rolesFor(time);
        expect(
          FibonacciClock.sumFor(painted, FibSquareRole.hours),
          FibonacciClock.hourValue(time),
        );
        expect(
          FibonacciClock.sumFor(painted, FibSquareRole.minutes),
          minute ~/ 5,
        );
      }
    }
  });

  test('export file name matches the Tavryn backup stamp', () {
    final now = DateTime(2026, 10, 23, 15, 4, 7);
    expect(
      ClockStorage.exportFileName(now: now),
      'Orlux_Backup_2026-10-23_15-04-07.json',
    );
    expect(
      ClockStorage.exportFileName(now: now, encrypted: true),
      'Orlux_Backup_2026-10-23_15-04-07.enc.json',
    );
  });

  test('export crypto round-trip', () {
    const json = '{"hello":"orlux"}';
    final envelope = ExportCrypto.encryptExport(
      plaintextJson: json,
      passphrase: '1234',
    );
    expect(
      ExportCrypto.decryptExport(envelope: envelope, passphrase: '1234'),
      json,
    );
  });
}
