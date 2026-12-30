/// International Fixed Calendar (Cotsworth / Eastman).
///
/// 13 months of 28 days. Year Day follows December 28. Leap Day follows
/// June 28 in Gregorian leap years. Both extra days have no weekday.
class FixedCalendar {
  FixedCalendar._();

  static const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'Sol',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const weekdays = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  static const shortWeekdays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

  static bool isLeapYear(int year) =>
      year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);

  static int dayOfYear(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day)
          .difference(DateTime.utc(date.year, 1, 1))
          .inDays +
      1;

  static FixedDate fromGregorian(DateTime date) {
    final leap = isLeapYear(date.year);
    final doy = dayOfYear(date);
    final yearLength = leap ? 366 : 365;
    if (doy == yearLength) {
      return FixedDate.yearDay(date.year);
    }
    if (leap && doy == 169) {
      return FixedDate.leapDay(date.year);
    }
    final adjusted = leap && doy > 169 ? doy - 1 : doy;
    final monthIndex = (adjusted - 1) ~/ 28;
    final day = (adjusted - 1) % 28 + 1;
    return FixedDate(
      year: date.year,
      monthIndex: monthIndex,
      day: day,
    );
  }

  static String format(DateTime date) {
    final fixed = fromGregorian(date);
    if (fixed.isYearDay) return 'Year Day';
    if (fixed.isLeapDay) return 'Leap Day';
    return '${fixed.monthName} ${fixed.day}  ·  ${fixed.weekdayName}';
  }
}

class FixedDate {
  const FixedDate({
    required this.year,
    required this.monthIndex,
    required this.day,
    this.isYearDay = false,
    this.isLeapDay = false,
  });

  factory FixedDate.yearDay(int year) => FixedDate(
        year: year,
        monthIndex: 12,
        day: 29,
        isYearDay: true,
      );

  factory FixedDate.leapDay(int year) => FixedDate(
        year: year,
        monthIndex: 5,
        day: 29,
        isLeapDay: true,
      );

  final int year;
  final int monthIndex;
  final int day;
  final bool isYearDay;
  final bool isLeapDay;

  bool get isIntercalary => isYearDay || isLeapDay;

  String get monthName => FixedCalendar.months[monthIndex];

  /// 1st is Sunday, 2nd Monday, and so on. Intercalary days have no weekday.
  int? get weekdayIndex => isIntercalary ? null : (day - 1) % 7;

  String get weekdayName {
    final index = weekdayIndex;
    if (index == null) return 'No weekday';
    return FixedCalendar.weekdays[index];
  }

  String get shortLabel {
    if (isYearDay) return 'Year Day';
    if (isLeapDay) return 'Leap Day';
    return '$monthName $day';
  }
}
