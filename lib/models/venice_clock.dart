import 'dart:math' as math;

import 'sundial_clock.dart';

/// Torre dell'Orologio astronomical dial on Piazza San Marco.
///
/// Italian hours (ora Italica) count from sunset. Orlux has no location
/// permission, so sunset uses Venice latitude 45.44°. The restored dial
/// places I on the right. XXIV is sunset.
class VeniceClock {
  VeniceClock._();

  static const double latitude = 45.44;

  static const List<String> romanHours = [
    'I',
    'II',
    'III',
    'IV',
    'V',
    'VI',
    'VII',
    'VIII',
    'IX',
    'X',
    'XI',
    'XII',
    'XIII',
    'XIV',
    'XV',
    'XVI',
    'XVII',
    'XVIII',
    'XIX',
    'XX',
    'XXI',
    'XXII',
    'XXIII',
    'XXIV',
  ];

  static const List<String> zodiacSigns = [
    'Aries',
    'Taurus',
    'Gemini',
    'Cancer',
    'Leo',
    'Virgo',
    'Libra',
    'Scorpio',
    'Sagittarius',
    'Capricorn',
    'Aquarius',
    'Pisces',
  ];

  static const List<String> zodiacShort = [
    'ARI',
    'TAU',
    'GEM',
    'CAN',
    'LEO',
    'VIR',
    'LIB',
    'SCO',
    'SAG',
    'CAP',
    'AQU',
    'PIS',
  ];

  static const List<String> months = [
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

  static double hourOf(DateTime time) =>
      time.hour + time.minute / 60.0 + time.second / 3600.0;

  static double sunsetHour(DateTime date) {
    return _eventHour(date, rising: false) ?? 18;
  }

  /// Hours elapsed since the most recent Venice sunset, 0 at sunset.
  static double hoursSinceSunset(DateTime time) {
    final todaySunset = sunsetHour(time);
    final now = hourOf(time);
    if (now >= todaySunset) return now - todaySunset;
    final yesterday = time.subtract(const Duration(days: 1));
    return (24 - sunsetHour(yesterday)) + now;
  }

  /// 1–24. XXIV is sunset and the first hour after it; I begins one hour later.
  static int italianHour(DateTime time) {
    final whole = hoursSinceSunset(time).floor();
    if (whole <= 0 || whole >= 24) return 24;
    return whole;
  }

  static String romanItalianHour(DateTime time) =>
      romanHours[italianHour(time) - 1];

  /// Canvas angle, 0 at the right. I sits on the right; numbers run clockwise.
  static double sunAngle(DateTime time) {
    final elapsed = hoursSinceSunset(time);
    return ((elapsed - 1) % 24) * (2 * math.pi / 24);
  }

  static double hourAngle(int hour) => (hour - 1) * (2 * math.pi / 24);

  /// Tropical sign from ecliptic longitude. Early January is Capricorn.
  static int zodiacIndex(DateTime time) {
    final n = time.difference(DateTime(time.year, 1, 1)).inDays + 1;
    var lon = (n - 80) * 360 / 365.25;
    lon %= 360;
    if (lon < 0) lon += 360;
    return (lon / 30).floor() % 12;
  }

  static String zodiacSign(DateTime time) => zodiacSigns[zodiacIndex(time)];

  static int panelHour(DateTime time) {
    final hour = time.hour % 12;
    return hour == 0 ? 12 : hour;
  }

  static String panelHourRoman(DateTime time) => romanHours[panelHour(time) - 1];

  /// De Lucia drums advance every 5 minutes: 00, 05, … 55.
  static int panelMinute(DateTime time) => (time.minute ~/ 5) * 5;

  static String panelMinuteLabel(DateTime time) =>
      panelMinute(time).toString().padLeft(2, '0');

  static double moonPhase(DateTime time) => SundialClock.moonPhase(time);

  static String moonPhaseLabel(DateTime time) =>
      SundialClock.moonPhaseLabel(moonPhase(time));

  static double? _eventHour(DateTime date, {required bool rising}) {
    final lat = latitude * math.pi / 180;
    final n = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
    final decl = 23.44 * math.pi / 180 * math.sin(2 * math.pi * (284 + n) / 365);
    final denom = math.cos(lat) * math.cos(decl);
    if (denom.abs() < 1e-9) return rising ? 0 : 24;
    final cosH = (0 - math.sin(lat) * math.sin(decl)) / denom;
    if (cosH > 1) return null;
    if (cosH < -1) return rising ? 0 : 24;
    final hours = math.acos(cosH.clamp(-1.0, 1.0)) * 12 / math.pi;
    return rising ? 12 - hours : 12 + hours;
  }
}
