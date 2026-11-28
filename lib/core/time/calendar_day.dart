class CalendarDay {
  final int epochDay;
  const CalendarDay(this.epochDay);

  factory CalendarDay.fromDateTime(DateTime currentDay) {

    final difference = DateTime.utc(currentDay.year, currentDay.month , currentDay.day).difference(DateTime.utc(1970, 1, 1));
    return CalendarDay(difference.inDays);

  }

}