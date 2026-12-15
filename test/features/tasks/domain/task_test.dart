import 'package:clock/clock.dart';
import 'package:dayflow/core/time/calendar_day.dart';
import 'package:dayflow/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';

final fixedNow = DateTime.utc(2026, 1, 2, 8);

Task buildTask({
  String title = 'Buy milk',
  String description = 'Two liters',
  String? parentId,
  CalendarDay? dueDay,
  String? categoryId,
  bool isDone = false,
  DateTime? completedAt,
  String? id,
}) {
  return Task(
    id: id,
    title: title,
    description: description,
    parentId: parentId,
    dueDay: dueDay,
    categoryId: categoryId,
    isDone: isDone,
    completedAt: completedAt,
    sortOrder: 1,
  );
}

void main() {
  group('Task constructor', () {
    test(
      'fills completedAt when isDone is true and completedAt is omitted',
      () {
        withClock(Clock.fixed(fixedNow), () {
          final task = buildTask(isDone: true);

          expect(task.completedAt, fixedNow);
        });
      },
    );

    test(
      'keeps completedAt empty when isDone is false even if a time is passed',
      () {
        final task = buildTask(isDone: false, completedAt: fixedNow);

        expect(task.completedAt, null);
      },
    );

    test('builds searchKey from lowercase title and description', () {
      final task = buildTask(title: 'Buy Milk', description: 'Two Liters');

      expect(task.searchKey, 'buy milk two liters');
    });

    test('generates a different id for each task when id is omitted', () {
      final first = buildTask();
      final second = buildTask();

      expect(first.id, isNotEmpty);
      expect(second.id, isNotEmpty);
      expect(first.id, isNot(second.id));
    });

    test('isRoot is true when parentId is null', () {
      expect(buildTask().isRoot, isTrue);
      expect(buildTask().isSubtask, isFalse);
    });

    test('isSubtask is true when parentId is set', () {
      final task = buildTask(parentId: 'parent');

      expect(task.isSubtask, isTrue);
      expect(task.isRoot, isFalse);
    });
  });

  group('Task.copyWith', () {
    test('keeps current values when no arguments are passed', () {
      final task = buildTask(
        parentId: 'parent',
        dueDay: const CalendarDay(100),
        categoryId: 'work',
      );

      final copy = task.copyWith();

      expect(copy.id, task.id);
      expect(copy.title, task.title);
      expect(copy.description, task.description);
      expect(copy.parentId, 'parent');
      expect(copy.dueDay, const CalendarDay(100));
      expect(copy.categoryId, 'work');
      expect(copy.isDone, isFalse);
    });

    test('updates title and description', () {
      final copy = buildTask().copyWith(
        title: 'Buy bread',
        description: 'One loaf',
      );

      expect(copy.title, 'Buy bread');
      expect(copy.description, 'One loaf');
    });

    test('clears parentId when null is passed', () {
      final copy = buildTask(parentId: 'parent').copyWith(parentId: null);

      expect(copy.parentId, null);
      expect(copy.isRoot, isTrue);
    });

    test('clears dueDay and categoryId when null is passed', () {
      final copy = buildTask(
        dueDay: const CalendarDay(100),
        categoryId: 'work',
      ).copyWith(dueDay: null, categoryId: null);

      expect(copy.dueDay, null);
      expect(copy.categoryId, null);
    });

    test('clears completedAt when isDone becomes false', () {
      final done = buildTask(isDone: true, completedAt: fixedNow);

      final copy = done.copyWith(isDone: false);

      expect(copy.isDone, isFalse);
      expect(copy.completedAt, null);
    });

    test('rebuilds searchKey from the new title and description', () {
      final copy = buildTask().copyWith(
        title: 'Call Mom',
        description: 'Tonight',
      );

      expect(copy.searchKey, 'call mom tonight');
    });
  });
}
