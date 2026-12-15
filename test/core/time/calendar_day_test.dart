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

    test('fromDateTime ignores time-of-day components', () {
      expect(
        CalendarDay.fromDateTime(DateTime(2007, 6, 14, 12, 12, 12)),
        CalendarDay.fromDateTime(DateTime(2007, 6, 14)),
      );
    });

    test('toDateTime returns local midnight with zeroed time components', () {
      final day = CalendarDay.fromDateTime(DateTime(2007, 6, 14));
      final dateTime = day.toDateTime();

      expect(dateTime.isUtc, false);
      expect(dateTime.hour, 0);
      expect(dateTime.minute, 0);
      expect(dateTime.second, 0);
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

  group('CalendarDay arithmetic', () {
    test('differenceInDays returns signed count within the same month', () {
      final dayOne = CalendarDay.fromDateTime(DateTime(2026, 11, 1));
      final dayTwo = CalendarDay.fromDateTime(DateTime(2026, 11, 25));

      expect(dayOne.differenceInDays(dayTwo), -24);
      expect(dayTwo.differenceInDays(dayOne), 24);
    });
    test('differenceInDays spans month boundaries including February', () {
      final dayOne = CalendarDay.fromDateTime(DateTime(2026, 1, 30));
      final dayTwo = CalendarDay.fromDateTime(DateTime(2026, 3, 2));

      expect(dayOne.differenceInDays(dayTwo), -31);
      expect(dayTwo.differenceInDays(dayOne), 31);
    });
    test('differenceInDays counts 366 days across a leap year', () {
      final dayOne = CalendarDay.fromDateTime(DateTime(2028, 1, 1));
      final dayTwo = CalendarDay.fromDateTime(DateTime(2029, 1, 1));

      expect(dayOne.differenceInDays(dayTwo), -366);
      expect(dayTwo.differenceInDays(dayOne), 366);
    });
    test('addDays returns a new day without mutating the original', () {
      final dayOne = CalendarDay(5);
      final dayTwo = dayOne.addDays(2);

      expect(dayOne, CalendarDay(5));
      expect(dayTwo, CalendarDay(7));
    });
    test('differenceInDays is zero for the same day', () {
      final day = CalendarDay(12);

      expect(day.differenceInDays(day), 0);
    });
    test('addDays moves backward when the count is negative', () {
      expect(CalendarDay(10).addDays(-3), CalendarDay(7));
    });
  });

  group('CalendarDay comparison', () {
    test('isBefore is true for an earlier day', () {
      expect(CalendarDay(4).isBefore(CalendarDay(5)), isTrue);
    });
    test('isAfter is true for a later day', () {
      expect(CalendarDay(6).isAfter(CalendarDay(5)), isTrue);
    });
    test('the same day is neither before nor after itself', () {
      final day = CalendarDay(8);

      expect(day.isBefore(day), isFalse);
      expect(day.isAfter(day), isFalse);
    });
    test('equal days share a hashCode and different days are not equal', () {
      expect(CalendarDay(3), CalendarDay(3));
      expect(CalendarDay(3).hashCode, CalendarDay(3).hashCode);
      expect(CalendarDay(3) == CalendarDay(4), isFalse);
    });
  });

  group('CalendarDay daylight saving resilience', () {
    test('full-year walk keeps sequential epochDays and stable DateTime round-trips', () {
      final start = CalendarDay.fromDateTime(DateTime(2024, 1, 1));
      final daysInYear = DateTime(
        2025,
        1,
        1,
      ).difference(DateTime(2024, 1, 1)).inDays;

      for (var i = 0; i < daysInYear; i++) {
        final day = start.addDays(i);

        expect(day.epochDay, start.epochDay + i);
        expect(CalendarDay.fromDateTime(day.toDateTime()), day);
      }
    });
  });

  group('CalendarDay weekday', () {
    test('matches DateTime.weekday for every day of a full year', () {
      final start = CalendarDay.fromDateTime(DateTime(2024, 1, 1));
      final daysInYear = DateTime(
        2025,
        1,
        1,
      ).difference(DateTime(2024, 1, 1)).inDays;

      for (var i = 0; i < daysInYear; i++) {
        final day = start.addDays(i);
        expect(day.weekday, day.toDateTime().weekday);
      }
    });
  });
}
