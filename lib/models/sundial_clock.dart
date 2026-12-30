import 'dart:math' as math;

/// 24-hour solar and lunar dial geometry.
///
/// Orlux has no location permission, so sunrise, sunset, and twilight use a
/// mid-latitude civil sky (40°). Daylight still shrinks in winter and grows
/// in summer. Moon phase uses the 2000-01-06 new moon.
class SundialClock {
  SundialClock._();

  static const double defaultLatitude = 40.0;
  static const double _synodicDays = 29.530588;
  static final DateTime _knownNewMoon = DateTime.utc(2000, 1, 6, 18, 14);

  static SolarDay solarDay(DateTime time, {double latitude = defaultLatitude}) {
    final sunrise = _eventHour(time, 0, rising: true, latitude: latitude);
    final sunset = _eventHour(time, 0, rising: false, latitude: latitude);
    final polarDay = sunrise == 0 && sunset == 24;
    final polarNight = sunrise == null || sunset == null;
    return SolarDay(
      astroDawn: _eventHour(time, -18, rising: true, latitude: latitude),
      nauticalDawn: _eventHour(time, -12, rising: true, latitude: latitude),
      civilDawn: _eventHour(time, -6, rising: true, latitude: latitude),
      sunrise: sunrise ?? 12,
      goldenMorningEnd:
          _eventHour(time, 6, rising: true, latitude: latitude) ??
              (sunrise ?? 12),
      goldenEveningStart:
          _eventHour(time, 6, rising: false, latitude: latitude) ??
              (sunset ?? 12),
      sunset: sunset ?? 12,
      civilDusk: _eventHour(time, -6, rising: false, latitude: latitude),
      nauticalDusk: _eventHour(time, -12, rising: false, latitude: latitude),
      astroDusk: _eventHour(time, -18, rising: false, latitude: latitude),
      polarDay: polarDay,
      polarNight: polarNight,
    );
  }

  static double hourOf(DateTime time) =>
      time.hour + time.minute / 60.0 + time.second / 3600.0;

  static bool sunIsUp(DateTime time) {
    final day = solarDay(time);
    if (day.polarDay) return true;
    if (day.polarNight) return false;
    final hour = hourOf(time);
    return hour >= day.sunrise && hour < day.sunset;
  }

  /// 0 at sunrise, 0.5 near solar noon, 1 at sunset.
  static double sunDayProgress(DateTime time) {
    final day = solarDay(time);
    if (day.polarDay) return (hourOf(time) / 24.0).clamp(0.0, 1.0);
    if (day.polarNight) return 0;
    final span = day.sunset - day.sunrise;
    if (span <= 0) return 0;
    return ((hourOf(time) - day.sunrise) / span).clamp(0.0, 1.0);
  }

  static double daylightHours(DateTime time) {
    final day = solarDay(time);
    if (day.polarDay) return 24;
    if (day.polarNight) return 0;
    return day.sunset - day.sunrise;
  }

  /// Share of today's daylight already elapsed, 0–100.
  static int dayPercent(DateTime time) {
    if (!sunIsUp(time)) return 0;
    return (sunDayProgress(time) * 100).round().clamp(0, 100);
  }

  /// 0 new, 0.5 full, 1 new again.
  static double moonPhase([DateTime? time]) {
    final utc = (time ?? DateTime.now()).toUtc();
    final days = utc.difference(_knownNewMoon).inSeconds / 86400.0;
    var phase = (days % _synodicDays) / _synodicDays;
    if (phase < 0) phase += 1;
    return phase;
  }

  static String moonPhaseLabel(double phase) {
    if (phase < 0.03 || phase > 0.97) return 'New moon';
    if (phase < 0.22) return 'Waxing crescent';
    if (phase < 0.28) return 'First quarter';
    if (phase < 0.47) return 'Waxing gibbous';
    if (phase < 0.53) return 'Full moon';
    if (phase < 0.72) return 'Waning gibbous';
    if (phase < 0.78) return 'Last quarter';
    return 'Waning crescent';
  }

  static int moonIllumination(double phase) {
    final lit = (1 - math.cos(2 * math.pi * phase)) / 2;
    return (lit * 100).round().clamp(0, 100);
  }

  /// New moon transits near noon; full moon transits near midnight.
  static ({double rise, double set}) moonWindow(DateTime time) {
    final transit = (12 + moonPhase(time) * 24) % 24;
    return (rise: (transit - 6 + 24) % 24, set: (transit + 6) % 24);
  }

  static bool moonIsUp(DateTime time) {
    final window = moonWindow(time);
    return hourInWindow(hourOf(time), window.rise, window.set);
  }

  static bool hourInWindow(double hour, double start, double end) {
    final h = hour % 24;
    if ((start - end).abs() < 0.001) return false;
    if (start < end) return h >= start && h < end;
    return h >= start || h < end;
  }

  static SolarPeriod periodAt(DateTime time, double hour) {
    final day = solarDay(time);
    if (day.polarDay) {
      if (hour >= day.goldenMorningEnd && hour < day.goldenEveningStart) {
        return SolarPeriod.day;
      }
      return SolarPeriod.golden;
    }
    if (day.polarNight) {
      if (_betweenDawn(hour, day.astroDawn, day.nauticalDawn)) {
        return SolarPeriod.astronomical;
      }
      if (_betweenDawn(hour, day.nauticalDawn, day.civilDawn)) {
        return SolarPeriod.nautical;
      }
      if (day.civilDawn != null && hour >= day.civilDawn! && hour < 12) {
        return SolarPeriod.civil;
      }
      if (day.civilDusk != null && hour >= 12 && hour < day.civilDusk!) {
        return SolarPeriod.civil;
      }
      return SolarPeriod.night;
    }

    if (hour >= day.sunrise && hour < day.sunset) {
      if (hour < day.goldenMorningEnd || hour >= day.goldenEveningStart) {
        return SolarPeriod.golden;
      }
      return SolarPeriod.day;
    }
    if (day.civilDawn != null &&
        hour >= day.civilDawn! &&
        hour < day.sunrise) {
      return SolarPeriod.civil;
    }
    if (hour >= day.sunset &&
        day.civilDusk != null &&
        hour < day.civilDusk!) {
      return SolarPeriod.civil;
    }
    if (day.nauticalDawn != null &&
        day.civilDawn != null &&
        hour >= day.nauticalDawn! &&
        hour < day.civilDawn!) {
      return SolarPeriod.nautical;
    }
    if (day.civilDusk != null &&
        day.nauticalDusk != null &&
        hour >= day.civilDusk! &&
        hour < day.nauticalDusk!) {
      return SolarPeriod.nautical;
    }
    if (day.astroDawn != null &&
        day.nauticalDawn != null &&
        hour >= day.astroDawn! &&
        hour < day.nauticalDawn!) {
      return SolarPeriod.astronomical;
    }
    if (day.nauticalDusk != null &&
        day.astroDusk != null &&
        hour >= day.nauticalDusk! &&
        hour < day.astroDusk!) {
      return SolarPeriod.astronomical;
    }
    return SolarPeriod.night;
  }

  static ({String label, DateTime at, Duration wait}) nextSolarEvent(
    DateTime time,
  ) {
    final today = solarDay(time);
    final tomorrow = solarDay(time.add(const Duration(days: 1)));
    final events = <({String label, double hour, int dayOffset})>[
      if (today.civilDawn != null)
        (label: 'Dawn', hour: today.civilDawn!, dayOffset: 0),
      if (!today.polarNight)
        (label: 'Sunrise', hour: today.sunrise, dayOffset: 0),
      if (!today.polarNight && !today.polarDay)
        (label: 'Sunset', hour: today.sunset, dayOffset: 0),
      if (today.civilDusk != null)
        (label: 'Dusk', hour: today.civilDusk!, dayOffset: 0),
      if (tomorrow.civilDawn != null)
        (label: 'Dawn', hour: tomorrow.civilDawn!, dayOffset: 1),
      if (!tomorrow.polarNight)
        (label: 'Sunrise', hour: tomorrow.sunrise, dayOffset: 1),
    ];
    events.sort((a, b) {
      final byDay = a.dayOffset.compareTo(b.dayOffset);
      return byDay != 0 ? byDay : a.hour.compareTo(b.hour);
    });

    final nowHour = hourOf(time);
    for (final event in events) {
      if (event.dayOffset == 0 && event.hour <= nowHour + 0.002) continue;
      final at = dateAtHour(time, event.hour, dayOffset: event.dayOffset);
      return (label: event.label, at: at, wait: at.difference(time));
    }
    final fallback = dateAtHour(time, tomorrow.sunrise, dayOffset: 1);
    return (
      label: 'Sunrise',
      at: fallback,
      wait: fallback.difference(time),
    );
  }

  static DateTime dateAtHour(
    DateTime day,
    double hour, {
    int dayOffset = 0,
  }) {
    final base = DateTime(day.year, day.month, day.day).add(
      Duration(days: dayOffset),
    );
    final wrapped = hour % 24;
    final totalMinutes = (wrapped * 60).round();
    return DateTime(
      base.year,
      base.month,
      base.day,
      totalMinutes ~/ 60,
      totalMinutes % 60,
    );
  }

  static String formatWait(Duration wait) {
    final safe = wait.isNegative ? Duration.zero : wait;
    final hours = safe.inHours;
    final minutes = safe.inMinutes % 60;
    if (hours <= 0) return '${minutes}m';
    return '${hours}h ${minutes}m';
  }

  /// Noon at the top, midnight at the bottom. Flutter 0 is 3 o'clock.
  static double angleForHour(double hour) =>
      math.pi / 2 + (hour % 24) / 24 * 2 * math.pi;

  static bool _betweenDawn(double hour, double? start, double? end) {
    if (start == null || end == null) return false;
    return hour >= start && hour < end;
  }

  static double? _eventHour(
    DateTime date,
    double altitudeDeg, {
    required bool rising,
    required double latitude,
  }) {
    final lat = latitude * math.pi / 180;
    final decl = _declinationRad(date);
    final alt = altitudeDeg * math.pi / 180;
    final denom = math.cos(lat) * math.cos(decl);
    if (denom.abs() < 1e-9) return rising ? 0 : 24;
    final cosH =
        (math.sin(alt) - math.sin(lat) * math.sin(decl)) / denom;
    if (cosH > 1) return null;
    if (cosH < -1) return rising ? 0 : 24;
    final hours = math.acos(cosH.clamp(-1.0, 1.0)) * 12 / math.pi;
    return rising ? 12 - hours : 12 + hours;
  }

  static double _declinationRad(DateTime date) {
    final n = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
    return 23.44 * math.pi / 180 * math.sin(2 * math.pi * (284 + n) / 365);
  }
}

enum SolarPeriod { night, astronomical, nautical, civil, golden, day }

class SolarDay {
  const SolarDay({
    required this.astroDawn,
    required this.nauticalDawn,
    required this.civilDawn,
    required this.sunrise,
    required this.goldenMorningEnd,
    required this.goldenEveningStart,
    required this.sunset,
    required this.civilDusk,
    required this.nauticalDusk,
    required this.astroDusk,
    required this.polarDay,
    required this.polarNight,
  });

  final double? astroDawn;
  final double? nauticalDawn;
  final double? civilDawn;
  final double sunrise;
  final double goldenMorningEnd;
  final double goldenEveningStart;
  final double sunset;
  final double? civilDusk;
  final double? nauticalDusk;
  final double? astroDusk;
  final bool polarDay;
  final bool polarNight;
}
