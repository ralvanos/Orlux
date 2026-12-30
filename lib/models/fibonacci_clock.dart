/// Fibonacci clock coloring after Philippe Chrétien.
///
/// Five squares with sides 1, 1, 2, 3, and 5. Hours use a 12-hour face
/// (12 is all five squares). Minutes are shown in 5-minute steps.
enum FibSquareRole { off, hours, minutes, both }

class FibonacciClock {
  FibonacciClock._();

  static const List<int> values = [1, 1, 2, 3, 5];

  static int hourValue(DateTime time) {
    final hour = time.hour % 12;
    return hour == 0 ? 12 : hour;
  }

  static int minuteUnits(DateTime time) => time.minute ~/ 5;

  /// One role per square in [values] order.
  static List<FibSquareRole> rolesFor(DateTime time) {
    return rolesForParts(
      hours: hourValue(time),
      minuteUnits: minuteUnits(time),
    );
  }

  static List<FibSquareRole> rolesForParts({
    required int hours,
    required int minuteUnits,
  }) {
    final hourTarget = hours.clamp(0, 12);
    final minuteTarget = minuteUnits.clamp(0, 11);
    List<FibSquareRole>? found;
    void search(int index, int hourSum, int minuteSum, List<FibSquareRole> acc) {
      if (found != null) return;
      if (hourSum > hourTarget || minuteSum > minuteTarget) return;
      if (index == values.length) {
        if (hourSum == hourTarget && minuteSum == minuteTarget) {
          found = List<FibSquareRole>.from(acc);
        }
        return;
      }
      const options = [
        FibSquareRole.off,
        FibSquareRole.hours,
        FibSquareRole.minutes,
        FibSquareRole.both,
      ];
      final value = values[index];
      for (final role in options) {
        acc.add(role);
        search(
          index + 1,
          hourSum +
              (role == FibSquareRole.hours || role == FibSquareRole.both
                  ? value
                  : 0),
          minuteSum +
              (role == FibSquareRole.minutes || role == FibSquareRole.both
                  ? value
                  : 0),
          acc,
        );
        acc.removeLast();
        if (found != null) return;
      }
    }

    search(0, 0, 0, <FibSquareRole>[]);
    return found ?? List<FibSquareRole>.filled(values.length, FibSquareRole.off);
  }

  static int sumFor(List<FibSquareRole> roles, FibSquareRole want) {
    var total = 0;
    for (var i = 0; i < values.length; i++) {
      final role = roles[i];
      if (role == want || role == FibSquareRole.both) {
        if (want == FibSquareRole.hours || want == FibSquareRole.minutes) {
          total += values[i];
        }
      }
    }
    return total;
  }
}
