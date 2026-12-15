import 'package:clock/clock.dart';
import 'package:dayflow/core/time/calendar_day.dart';
import 'package:dayflow/database/app_database.dart';
import 'package:dayflow/database/daos/tasks_dao.dart';
import 'package:dayflow/database/models/child_stats.dart';
import 'package:dayflow/database/models/search_projection.dart';
import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_database.dart';

const today = CalendarDay(100);
const yesterday = CalendarDay(99);
const tomorrow = CalendarDay(101);
final fixedTime = DateTime.utc(2026, 1, 1);

void main() {
  late AppDatabase db;
  late TasksDao dao;

  setUp(() {
    db = openTestDatabase();
    dao = db.tasksDao;
  });

  group('watchRootsForDay', () {
    test('returns only root tasks for the requested day', () async {
      await insertTask(dao, id: 'today-root', dueDay: today.epochDay);

      final rows = await dao.watchRootsForDay(today).first;

      expect(idsOf(rows), ['today-root']);
    });

    test('ignores roots scheduled on another day', () async {
      await insertTask(dao, id: 'today-root', dueDay: today.epochDay);
      await insertTask(dao, id: 'tomorrow-root', dueDay: tomorrow.epochDay);

      final rows = await dao.watchRootsForDay(today).first;

      expect(idsOf(rows), ['today-root']);
    });

    test('ignores subtasks of a root on that day', () async {
      await insertTask(dao, id: 'today-root', dueDay: today.epochDay);
      await insertTask(dao, id: 'child', parentId: 'today-root');

      final rows = await dao.watchRootsForDay(today).first;

      expect(idsOf(rows), ['today-root']);
    });

    test('returns an empty list when the day has no tasks', () async {
      final rows = await dao.watchRootsForDay(today).first;

      expect(rows, isEmpty);
    });

    test('puts incomplete tasks before completed tasks', () async {
      await insertTask(
        dao,
        id: 'done',
        dueDay: today.epochDay,
        isDone: true,
        sortOrder: 0,
      );
      await insertTask(
        dao,
        id: 'open',
        dueDay: today.epochDay,
        isDone: false,
        sortOrder: 1,
      );

      final rows = await dao.watchRootsForDay(today).first;

      expect(idsOf(rows), ['open', 'done']);
    });

    test('orders timed tasks by due minute', () async {
      await insertTask(
        dao,
        id: 'late',
        dueDay: today.epochDay,
        dueMinute: 10 * 60,
        sortOrder: 0,
      );
      await insertTask(
        dao,
        id: 'early',
        dueDay: today.epochDay,
        dueMinute: 9 * 60,
        sortOrder: 1,
      );

      final rows = await dao.watchRootsForDay(today).first;

      expect(idsOf(rows), ['early', 'late']);
    });

    test('puts timed tasks before untimed tasks', () async {
      await insertTask(
        dao,
        id: 'untimed',
        dueDay: today.epochDay,
        sortOrder: 0,
      );
      await insertTask(
        dao,
        id: 'timed',
        dueDay: today.epochDay,
        dueMinute: 8 * 60,
        sortOrder: 1,
      );

      final rows = await dao.watchRootsForDay(today).first;

      expect(idsOf(rows), ['timed', 'untimed']);
    });

    test('orders untimed tasks by sortOrder', () async {
      await insertTask(dao, id: 'second', dueDay: today.epochDay, sortOrder: 2);
      await insertTask(dao, id: 'first', dueDay: today.epochDay, sortOrder: 1);

      final rows = await dao.watchRootsForDay(today).first;

      expect(idsOf(rows), ['first', 'second']);
    });

    test(
      'puts an incomplete untimed task before a completed timed task',
      () async {
        await insertTask(
          dao,
          id: 'done-timed',
          dueDay: today.epochDay,
          dueMinute: 8 * 60,
          isDone: true,
          sortOrder: 0,
        );
        await insertTask(
          dao,
          id: 'open-untimed',
          dueDay: today.epochDay,
          sortOrder: 1,
        );

        final rows = await dao.watchRootsForDay(today).first;

        expect(idsOf(rows), ['open-untimed', 'done-timed']);
      },
    );

    test('emits a new snapshot after a task is added', () async {
      final nextNonEmpty = dao
          .watchRootsForDay(today)
          .firstWhere((rows) => rows.isNotEmpty);

      await insertTask(dao, id: 'added', dueDay: today.epochDay);

      expect(idsOf(await nextNonEmpty), ['added']);
    });
  });

  group('watchChildren', () {
    test('returns only direct children of the given parent', () async {
      await insertTask(dao, id: 'parent', dueDay: today.epochDay);
      await insertTask(dao, id: 'other', dueDay: today.epochDay);
      await insertTask(dao, id: 'child', parentId: 'parent');
      await insertTask(dao, id: 'other-child', parentId: 'other');

      final rows = await dao.watchChildren('parent').first;

      expect(idsOf(rows), ['child']);
    });

    test('does not include grandchildren', () async {
      await insertTask(dao, id: 'parent', dueDay: today.epochDay);
      await insertTask(dao, id: 'child', parentId: 'parent');
      await insertTask(dao, id: 'grandchild', parentId: 'child');

      final rows = await dao.watchChildren('parent').first;

      expect(idsOf(rows), ['child']);
    });

    test('returns an empty list when the parent has no children', () async {
      await insertTask(dao, id: 'parent', dueDay: today.epochDay);

      final rows = await dao.watchChildren('parent').first;

      expect(rows, isEmpty);
    });

    test(
      'orders children with incomplete tasks first, then sortOrder',
      () async {
        await insertTask(dao, id: 'parent', dueDay: today.epochDay);
        await insertTask(
          dao,
          id: 'done',
          parentId: 'parent',
          isDone: true,
          sortOrder: 0,
        );
        await insertTask(dao, id: 'later', parentId: 'parent', sortOrder: 2);
        await insertTask(dao, id: 'sooner', parentId: 'parent', sortOrder: 1);

        final rows = await dao.watchChildren('parent').first;

        expect(idsOf(rows), ['sooner', 'later', 'done']);
      },
    );
  });

  group('watchChildStats', () {
    test('returns an empty list when parentIds is empty', () async {
      await insertTask(dao, id: 'parent', dueDay: today.epochDay);
      await insertTask(dao, id: 'child', parentId: 'parent');

      final stats = await dao.watchChildStats([]).first;

      expect(stats, isEmpty);
    });

    test('counts direct children and how many are done', () async {
      await insertTask(dao, id: 'parent', dueDay: today.epochDay);
      await insertTask(dao, id: 'a', parentId: 'parent', isDone: true);
      await insertTask(dao, id: 'b', parentId: 'parent');
      await insertTask(dao, id: 'c', parentId: 'parent');

      final stats = await dao.watchChildStats(['parent']).first;
      final parentStats = statsFor(stats, 'parent');

      expect(parentStats.total, 3);
      expect(parentStats.done, 1);
    });

    test('counts only direct children, not grandchildren', () async {
      await insertTask(dao, id: 'parent', dueDay: today.epochDay);
      await insertTask(dao, id: 'child', parentId: 'parent');
      await insertTask(dao, id: 'grandchild', parentId: 'child');

      final stats = await dao.watchChildStats(['parent']).first;
      final parentStats = statsFor(stats, 'parent');

      expect(parentStats.total, 1);
      expect(parentStats.done, 0);
    });

    test('returns separate counters for each requested parent', () async {
      await insertTask(dao, id: 'one', dueDay: today.epochDay);
      await insertTask(dao, id: 'two', dueDay: today.epochDay);
      await insertTask(dao, id: 'one-a', parentId: 'one', isDone: true);
      await insertTask(dao, id: 'two-a', parentId: 'two');
      await insertTask(dao, id: 'two-b', parentId: 'two');

      final stats = await dao.watchChildStats(['one', 'two']).first;

      expect(statsFor(stats, 'one').total, 1);
      expect(statsFor(stats, 'one').done, 1);
      expect(statsFor(stats, 'two').total, 2);
      expect(statsFor(stats, 'two').done, 0);
    });

    test('omits a parent that has no children', () async {
      await insertTask(dao, id: 'empty-parent', dueDay: today.epochDay);
      await insertTask(dao, id: 'with-child', dueDay: today.epochDay);
      await insertTask(dao, id: 'child', parentId: 'with-child');

      final stats = await dao.watchChildStats([
        'empty-parent',
        'with-child',
      ]).first;

      expect(stats.map((item) => item.parentId), ['with-child']);
    });
  });

  group('descendantsOf', () {
    test('returns every descendant on a tree of depth 6', () async {
      await insertDepthSixTree(dao);

      final rows = await dao.descendantsOf('a');

      expect(idsOf(rows).toSet(), {'b', 'c', 'd', 'e', 'f', 'g'});
    });

    test('does not include the starting task', () async {
      await insertDepthSixTree(dao);

      final rows = await dao.descendantsOf('a');

      expect(idsOf(rows), isNot(contains('a')));
    });

    test('returns an empty list when the task has no children', () async {
      await insertTask(dao, id: 'leaf', dueDay: today.epochDay);

      final rows = await dao.descendantsOf('leaf');

      expect(rows, isEmpty);
    });

    test('does not include siblings or cousins', () async {
      await insertTask(dao, id: 'root', dueDay: today.epochDay);
      await insertTask(dao, id: 'left', parentId: 'root');
      await insertTask(dao, id: 'right', parentId: 'root');
      await insertTask(dao, id: 'left-child', parentId: 'left');
      await insertTask(dao, id: 'right-child', parentId: 'right');

      final rows = await dao.descendantsOf('left');

      expect(idsOf(rows).toSet(), {'left-child'});
    });
  });

  group('ancestorsOf', () {
    test(
      'returns the path from parent up to the root on a depth-6 tree',
      () async {
        await insertDepthSixTree(dao);

        final rows = await dao.ancestorsOf('g');

        expect(idsOf(rows), ['f', 'e', 'd', 'c', 'b', 'a']);
      },
    );

    test('does not include the starting task', () async {
      await insertDepthSixTree(dao);

      final rows = await dao.ancestorsOf('g');

      expect(idsOf(rows), isNot(contains('g')));
    });

    test('returns an empty list for a root task', () async {
      await insertTask(dao, id: 'root', dueDay: today.epochDay);

      final rows = await dao.ancestorsOf('root');

      expect(rows, isEmpty);
    });

    test('lists the nearest parent first', () async {
      await insertDepthSixTree(dao);

      final rows = await dao.ancestorsOf('d');

      expect(idsOf(rows), ['c', 'b', 'a']);
    });

    test('throws when the task id does not exist', () async {
      await expectLater(dao.ancestorsOf('missing'), throwsA(anything));
    });
  });

  group('cascade delete', () {
    test('deleting a parent also deletes children and grandchildren', () async {
      await insertTask(dao, id: 'parent', dueDay: today.epochDay);
      await insertTask(dao, id: 'child', parentId: 'parent');
      await insertTask(dao, id: 'grandchild', parentId: 'child');

      await (dao.delete(
        dao.tasks,
      )..where((task) => task.id.equals('parent'))).go();

      expect(await remainingIds(dao), isEmpty);
    });

    test('keeps a sibling root after deleting another root', () async {
      await insertTask(dao, id: 'keep', dueDay: today.epochDay);
      await insertTask(dao, id: 'remove', dueDay: today.epochDay);
      await insertTask(dao, id: 'remove-child', parentId: 'remove');

      await (dao.delete(
        dao.tasks,
      )..where((task) => task.id.equals('remove'))).go();

      expect(await remainingIds(dao), ['keep']);
    });

    test(
      'deleting a middle node removes its descendants and keeps the parent',
      () async {
        await insertTask(dao, id: 'parent', dueDay: today.epochDay);
        await insertTask(dao, id: 'middle', parentId: 'parent');
        await insertTask(dao, id: 'leaf', parentId: 'middle');

        await (dao.delete(
          dao.tasks,
        )..where((task) => task.id.equals('middle'))).go();

        expect(await remainingIds(dao), ['parent']);
      },
    );
  });

  group('daysWithTasks', () {
    test('returns days inside the range that have root tasks', () async {
      await insertTask(dao, id: 'from-day', dueDay: yesterday.epochDay);
      await insertTask(dao, id: 'today', dueDay: today.epochDay);

      final days = await dao.daysWithTasks(yesterday, today);

      expect(days, {yesterday, today});
    });

    test('includes both range bounds', () async {
      await insertTask(dao, id: 'start', dueDay: yesterday.epochDay);
      await insertTask(dao, id: 'end', dueDay: tomorrow.epochDay);

      final days = await dao.daysWithTasks(yesterday, tomorrow);

      expect(days, {yesterday, tomorrow});
    });

    test('ignores days outside the range', () async {
      await insertTask(dao, id: 'before', dueDay: yesterday.epochDay - 1);
      await insertTask(dao, id: 'inside', dueDay: today.epochDay);
      await insertTask(dao, id: 'after', dueDay: tomorrow.epochDay + 1);

      final days = await dao.daysWithTasks(today, today);

      expect(days, {today});
    });

    test('ignores subtasks because they have no due day', () async {
      await insertTask(dao, id: 'root', dueDay: today.epochDay);
      await insertTask(dao, id: 'child', parentId: 'root');

      final days = await dao.daysWithTasks(today, today);

      expect(days, {today});
    });

    test('returns each day only once when several tasks share it', () async {
      await insertTask(dao, id: 'one', dueDay: today.epochDay);
      await insertTask(dao, id: 'two', dueDay: today.epochDay);

      final days = await dao.daysWithTasks(today, today);

      expect(days, {today});
      expect(days, hasLength(1));
    });

    test('returns an empty set when the range has no tasks', () async {
      final days = await dao.daysWithTasks(today, tomorrow);

      expect(days, isEmpty);
    });

    test('ignores a root that has no due day', () async {
      await insertTask(dao, id: 'unscheduled');
      await insertTask(dao, id: 'scheduled', dueDay: today.epochDay);

      final days = await dao.daysWithTasks(today, today);

      expect(days, {today});
    });

    test('returns an empty set when from is after to', () async {
      await insertTask(dao, id: 'today', dueDay: today.epochDay);

      final days = await dao.daysWithTasks(tomorrow, yesterday);

      expect(days, isEmpty);
    });
  });

  group('watchOverdue', () {
    test('returns incomplete root tasks before today', () async {
      await insertTask(dao, id: 'overdue', dueDay: yesterday.epochDay);

      final rows = await dao.watchOverdue(today).first;

      expect(idsOf(rows), ['overdue']);
    });

    test('ignores tasks due today', () async {
      await insertTask(dao, id: 'today-task', dueDay: today.epochDay);

      final rows = await dao.watchOverdue(today).first;

      expect(rows, isEmpty);
    });

    test('ignores future tasks', () async {
      await insertTask(dao, id: 'future', dueDay: tomorrow.epochDay);

      final rows = await dao.watchOverdue(today).first;

      expect(rows, isEmpty);
    });

    test('ignores completed overdue tasks', () async {
      await insertTask(
        dao,
        id: 'done-overdue',
        dueDay: yesterday.epochDay,
        isDone: true,
      );

      final rows = await dao.watchOverdue(today).first;

      expect(rows, isEmpty);
    });

    test('ignores subtasks', () async {
      await insertTask(dao, id: 'root', dueDay: yesterday.epochDay);
      await insertTask(
        dao,
        id: 'child',
        parentId: 'root',
        dueDay: yesterday.epochDay,
      );

      final rows = await dao.watchOverdue(today).first;

      expect(idsOf(rows), ['root']);
    });

    test('ignores a root that has no due day', () async {
      await insertTask(dao, id: 'unscheduled');

      final rows = await dao.watchOverdue(today).first;

      expect(rows, isEmpty);
    });
  });

  group('rolloverOverdue', () {
    test('moves incomplete overdue roots to today', () async {
      await insertTask(dao, id: 'overdue', dueDay: yesterday.epochDay);

      await dao.rolloverOverdue(today);

      expect((await taskById(dao, 'overdue')).dueDay, today.epochDay);
    });

    test(
      'stores the original day in rolledFrom on the first rollover',
      () async {
        await insertTask(dao, id: 'overdue', dueDay: yesterday.epochDay);

        await dao.rolloverOverdue(today);

        expect((await taskById(dao, 'overdue')).rolledFrom, yesterday.epochDay);
      },
    );

    test('keeps the original rolledFrom on a second rollover', () async {
      await insertTask(
        dao,
        id: 'overdue',
        dueDay: yesterday.epochDay,
        rolledFrom: yesterday.epochDay - 3,
      );

      await dao.rolloverOverdue(today);

      final row = await taskById(dao, 'overdue');
      expect(row.dueDay, today.epochDay);
      expect(row.rolledFrom, yesterday.epochDay - 3);
    });

    test('does not move completed overdue tasks', () async {
      await insertTask(
        dao,
        id: 'done-overdue',
        dueDay: yesterday.epochDay,
        isDone: true,
      );

      await dao.rolloverOverdue(today);

      expect((await taskById(dao, 'done-overdue')).dueDay, yesterday.epochDay);
    });

    test('does not move tasks due today or in the future', () async {
      await insertTask(dao, id: 'today-task', dueDay: today.epochDay);
      await insertTask(dao, id: 'future', dueDay: tomorrow.epochDay);

      await dao.rolloverOverdue(today);

      expect((await taskById(dao, 'today-task')).dueDay, today.epochDay);
      expect((await taskById(dao, 'future')).dueDay, tomorrow.epochDay);
    });

    test('does not update a subtask of an overdue parent', () async {
      await insertTask(dao, id: 'root', dueDay: yesterday.epochDay);
      await insertTask(dao, id: 'child', parentId: 'root');

      await dao.rolloverOverdue(today);

      final child = await taskById(dao, 'child');
      expect(child.dueDay, null);
      expect(child.rolledFrom, null);
      expect((await taskById(dao, 'root')).dueDay, today.epochDay);
    });

    test('does not move a root that has no due day', () async {
      await insertTask(dao, id: 'unscheduled');

      await dao.rolloverOverdue(today);

      expect((await taskById(dao, 'unscheduled')).dueDay, null);
    });

    test('updates updatedAt on a rolled task', () async {
      await insertTask(dao, id: 'overdue', dueDay: yesterday.epochDay);
      final rolledAt = DateTime.utc(2026, 2, 1, 7);

      await withClock(Clock.fixed(rolledAt), () {
        return dao.rolloverOverdue(today);
      });

      expect(
        (await taskById(dao, 'overdue')).updatedAt.toUtc(),
        rolledAt.toUtc(),
      );
    });
  });

  group('searchProjection', () {
    test('returns light fields for roots and subtasks', () async {
      await insertTask(dao, id: 'root', dueDay: today.epochDay);
      await insertTask(dao, id: 'child', parentId: 'root');

      final rows = await dao.searchProjection().first;
      final byId = {for (final row in rows) row.id: row};

      expect(byId.keys, unorderedEquals(['root', 'child']));
      expect(byId['root']!.parentId, null);
      expect(byId['child']!.parentId, 'root');
    });

    test(
      'returns saved searchKey, done state, due day, and category',
      () async {
        await db
            .into(db.categories)
            .insert(
              CategoriesCompanion.insert(
                id: 'work',
                name: 'Work',
                color: 1,
                sortOrder: 0,
              ),
            );
        await insertTask(
          dao,
          id: 'task',
          dueDay: today.epochDay,
          isDone: true,
          categoryId: 'work',
          searchKey: 'buy milk',
        );

        final rows = await dao.searchProjection().first;
        final SearchProjection row = rows.single;

        expect(row.id, 'task');
        expect(row.searchKey, 'buy milk');
        expect(row.isDone, isTrue);
        expect(row.dueDay, today.epochDay);
        expect(row.categoryId, 'work');
      },
    );

    test('returns an empty list when the database has no tasks', () async {
      final rows = await dao.searchProjection().first;

      expect(rows, isEmpty);
    });
  });
}

Future<void> insertTask(
  TasksDao dao, {
  required String id,
  String? parentId,
  int? dueDay,
  int? dueMinute,
  int? rolledFrom,
  String? categoryId,
  bool isDone = false,
  double sortOrder = 0,
  String? searchKey,
}) {
  return dao
      .into(dao.tasks)
      .insert(
        TasksCompanion.insert(
          id: id,
          title: id,
          sortOrder: sortOrder,
          searchKey: searchKey ?? id,
          createdAt: fixedTime,
          updatedAt: fixedTime,
          parentId: Value(parentId),
          dueDay: Value(dueDay),
          dueMinute: Value(dueMinute),
          rolledFrom: Value(rolledFrom),
          categoryId: Value(categoryId),
          isDone: Value(isDone),
        ),
      );
}

Future<void> insertDepthSixTree(TasksDao dao) async {
  await insertTask(dao, id: 'a', dueDay: today.epochDay);
  await insertTask(dao, id: 'b', parentId: 'a');
  await insertTask(dao, id: 'c', parentId: 'b');
  await insertTask(dao, id: 'd', parentId: 'c');
  await insertTask(dao, id: 'e', parentId: 'd');
  await insertTask(dao, id: 'f', parentId: 'e');
  await insertTask(dao, id: 'g', parentId: 'f');
}

List<String> idsOf(List<TaskRow> rows) {
  return [for (final row in rows) row.id];
}

ChildStats statsFor(List<ChildStats> stats, String parentId) {
  return stats.firstWhere((item) => item.parentId == parentId);
}

Future<TaskRow> taskById(TasksDao dao, String id) {
  return (dao.select(
    dao.tasks,
  )..where((task) => task.id.equals(id))).getSingle();
}

Future<List<String>> remainingIds(TasksDao dao) async {
  final rows = await dao.select(dao.tasks).get();
  final ids = idsOf(rows)..sort();
  return ids;
}
