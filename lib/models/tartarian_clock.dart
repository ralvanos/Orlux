/// 17-hour rotating dial after the 17th-century Spasskaya / “Tartarian” clock.
///
/// Day hours run 06:00–23:00 (17 hours). Night hours run 23:00–06:00 (7 hours).
/// The dial turns; a sun-ray at the top stays still.
class TartarianClock {
  TartarianClock._();

  static const int dayStartHour = 6;
  static const int nightStartHour = 23;
  static const int dayHours = 17;
  static const int nightHours = 7;

  static const List<String> slavicHours = [
    'А',
    'В',
    'Г',
    'Д',
    'Е',
    'Ѕ',
    'З',
    'И',
    'Ѳ',
    'І',
    'АІ',
    'ВІ',
    'ГІ',
    'ДІ',
    'ЕІ',
    'ЅІ',
    'ЗІ',
  ];

  static bool isDay(DateTime time) =>
      time.hour >= dayStartHour && time.hour < nightStartHour;

  static DateTime periodStart(DateTime time) {
    if (isDay(time)) {
      return DateTime(time.year, time.month, time.day, dayStartHour);
    }
    if (time.hour >= nightStartHour) {
      return DateTime(time.year, time.month, time.day, nightStartHour);
    }
    final yesterday = time.subtract(const Duration(days: 1));
    return DateTime(
      yesterday.year,
      yesterday.month,
      yesterday.day,
      nightStartHour,
    );
  }

  static int periodHours(DateTime time) => isDay(time) ? dayHours : nightHours;

  /// 1-based hour in the current day or night track.
  static int hourNumber(DateTime time) {
    final elapsed = time.difference(periodStart(time));
    final hour = elapsed.inHours + 1;
    final max = periodHours(time);
    if (hour < 1) return 1;
    if (hour > max) return max;
    return hour;
  }

  static String slavicHour(DateTime time) => slavicHours[hourNumber(time) - 1];

  /// 0..1 through the current day or night track, including minutes and seconds.
  static double periodProgress(DateTime time) {
    final start = periodStart(time);
    final elapsedMs = time.difference(start).inMilliseconds;
    final spanMs = periodHours(time) * Duration.millisecondsPerHour;
    if (spanMs <= 0) return 0;
    return (elapsedMs / spanMs).clamp(0.0, 1.0);
  }

  /// Radians to rotate the dial so the current hour sits under the fixed ray.
  /// Marks are spaced as 17 equal divisions even during the 7-hour night.
  static double dialRotation(DateTime time) {
    final start = periodStart(time);
    final elapsedHours =
        time.difference(start).inMilliseconds / Duration.millisecondsPerHour;
    return -elapsedHours * (2 * 3.141592653589793 / dayHours);
  }

  static String trackLabel(DateTime time) => isDay(time) ? 'Day' : 'Night';
}
