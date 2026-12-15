import 'package:clock/clock.dart';
import 'package:dayflow/core/time/app_clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dayflow/core/time/calendar_day.dart';

void main() {
  group('AppClock', () {
    test('today returns the fixed calendar day', () {
      withClock(Clock.fixed(DateTime(2024, 11, 11)), () {
        expect(
          AppClock.today(),
          CalendarDay.fromDateTime(DateTime(2024, 11, 11)),
        );
      });
    });

    test('today keeps the same calendar day at 23:59', () {
      withClock(Clock.fixed(DateTime(2024, 11, 11, 23, 59)), () {
        expect(
          AppClock.today(),
          CalendarDay.fromDateTime(DateTime(2024, 11, 11)),
        );
      });
    });
  });
}
