final class CalendarDay {
  final int epochDay;
  int get weekday => (epochDay + 3) % 7 + 1;

  const CalendarDay(this.epochDay);

  factory CalendarDay.fromDateTime(DateTime currentDay) {
    final difference = DateTime.utc(
      currentDay.year,
      currentDay.month,
      currentDay.day,
    ).difference(DateTime.utc(1970, 1, 1));
    return CalendarDay(difference.inDays);
  }

  DateTime toDateTime() {
    final utcDate = DateTime.utc(1970, 1, 1).add(Duration(days: epochDay));
    return DateTime(utcDate.year, utcDate.month, utcDate.day);
  }

  CalendarDay addDays(int days) {
    return CalendarDay(epochDay + days);
  }

  int differenceInDays(CalendarDay other) {
    return epochDay - other.epochDay;
  }

  bool isBefore(CalendarDay other) => epochDay < other.epochDay;

  bool isAfter(CalendarDay other) => epochDay > other.epochDay;

  @override
  bool operator ==(Object other) {
    return other is CalendarDay && epochDay == other.epochDay;
  }

  @override
  int get hashCode => epochDay.hashCode;

  // for testing
  @override
  String toString() => 'CalendarDay($epochDay)';
}
