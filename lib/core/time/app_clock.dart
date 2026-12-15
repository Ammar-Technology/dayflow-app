import 'package:dayflow/core/time/calendar_day.dart';
import 'package:clock/clock.dart';

final class AppClock {
  AppClock._();
  static CalendarDay today() {
    return CalendarDay.fromDateTime(clock.now());
  }
}
