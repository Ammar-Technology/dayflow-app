import 'package:dayflow/core/time/calendar_day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalendarDay DateTime conversion', () {
    test('round-trip from DateTime preserves the same calendar day', () {
      final day = CalendarDay.fromDateTime(DateTime(2026, 11, 25));
      final dayAfterConversion = CalendarDay.fromDateTime(day.toDateTime());

      expect(dayAfterConversion, day);
    });

    test('maps dates around Unix epoch to expected epochDay values', () {
      final dayMinusOne = CalendarDay.fromDateTime(DateTime(1969, 12, 31));
      final dayZero = CalendarDay.fromDateTime(DateTime(1970, 1, 1));
      final dayOne = CalendarDay.fromDateTime(DateTime(1970, 1, 2));
      expect(dayMinusOne.epochDay, -1);
      expect(dayZero.epochDay, 0);
      expect(dayOne.epochDay, 1);
    });

    test('toDateTime returns local midnight with zeroed time components', () {
      final day = CalendarDay.fromDateTime(DateTime(2007, 6, 14, 12, 12, 12));
      final dayAfterConversion = day.toDateTime();
      expect(
        CalendarDay.fromDateTime(DateTime(2007, 6, 14, 12, 12, 12)),
        CalendarDay.fromDateTime(DateTime(2007, 6, 14)),
      );
      expect(dayAfterConversion.isUtc, false);
      expect(dayAfterConversion.hour, 0);
      expect(dayAfterConversion.minute, 0);
      expect(dayAfterConversion.second, 0);
    });

    test('round-trip preserves leap day February 29', () {
      final day = CalendarDay.fromDateTime(DateTime.utc(2028, 2, 29));
      final dateTime = day.toDateTime();
      final dayAfterConversion = CalendarDay.fromDateTime(dateTime);
      expect(dayAfterConversion, day);
      expect(dateTime.month, 2);
      expect(dateTime.day, 29);
    });
  });

}
