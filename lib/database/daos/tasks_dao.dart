import 'package:clock/clock.dart';
import 'package:dayflow/core/time/calendar_day.dart';
import 'package:dayflow/database/app_database.dart';
import 'package:dayflow/database/models/child_stats.dart';
import 'package:dayflow/database/models/search_projection.dart';
import 'package:dayflow/database/tables/tasks_table.dart';
import 'package:drift/drift.dart';

part 'tasks_dao.g.dart';

@DriftAccessor(tables: [Tasks])
class TasksDao extends DatabaseAccessor<AppDatabase> with _$TasksDaoMixin {
  TasksDao(super.db);

  Stream<List<TaskRow>> watchOverdue(CalendarDay today) {
    return (select(tasks)..where(
          (taskTable) =>
              taskTable.parentId.isNull() &
              taskTable.isDone.equals(false) &
              taskTable.dueDay.isSmallerThanValue(today.epochDay),
        ))
        .watch();
  }

  Stream<List<TaskRow>> watchRootsForDay(CalendarDay day) {
    return (select(tasks)
          ..where(
            (taskTable) =>
                taskTable.parentId.isNull() &
                taskTable.dueDay.equals(day.epochDay),
          )
          ..orderBy(_listOrdering))
        .watch();
  }

  Stream<List<TaskRow>> watchChildren(String parentId) {
    return (select(tasks)
          ..where((taskTable) => taskTable.parentId.equals(parentId))
          ..orderBy(_listOrdering))
        .watch();
  }

  Stream<List<ChildStats>> watchChildStats(List<String> parentIds) {
    if (parentIds.isEmpty) {
      return Stream.value([]);
    }

    final totalCount = countAll();
    final doneCount = countAll(filter: tasks.isDone.equals(true));

    final query = selectOnly(tasks)
      ..addColumns([tasks.parentId, totalCount, doneCount])
      ..where(tasks.parentId.isIn(parentIds))
      ..groupBy([tasks.parentId]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return ChildStats(
          parentId: row.read(tasks.parentId)!,
          total: row.read(totalCount)!,
          done: row.read(doneCount)!,
        );
      }).toList();
    });
  }

  Future<List<TaskRow>> descendantsOf(String id) async {
    final results = <TaskRow>[];
    var frontierIds = [id];

    while (frontierIds.isNotEmpty) {
      final children = await (select(
        tasks,
      )..where((taskTable) => taskTable.parentId.isIn(frontierIds))).get();

      results.addAll(children);
      frontierIds = [for (final child in children) child.id];
    }

    return results;
  }

  Future<List<TaskRow>> ancestorsOf(String id) async {
    final results = <TaskRow>[];
    final mainTask = await (select(
      tasks,
    )..where((taskTable) => taskTable.id.equals(id))).getSingle();
    if (mainTask.parentId == null) {
      return [];
    }
    var parentTask =
        await (select(tasks)
              ..where((taskTable) => taskTable.id.equals(mainTask.parentId!)))
            .getSingle();
    while (true) {
      results.add(parentTask);
      if (parentTask.parentId == null) {
        break;
      }
      parentTask =
          await (select(tasks)..where(
                (taskTable) => taskTable.id.equals(parentTask.parentId!),
              ))
              .getSingle();
    }
    return results;
  }

  Future<Set<CalendarDay>> daysWithTasks(
    CalendarDay from,
    CalendarDay to,
  ) async {
    final result = <CalendarDay>{};

    final tasksQuery =
        await (select(tasks)..where(
              (taskTable) =>
                  taskTable.parentId.isNull() &
                  taskTable.dueDay.isBiggerOrEqualValue(from.epochDay) &
                  taskTable.dueDay.isSmallerOrEqualValue(to.epochDay),
            ))
            .get();

    for (final task in tasksQuery) {
      result.add(CalendarDay(task.dueDay!));
    }
    return result;
  }

  Future<void> rolloverOverdue(CalendarDay today) {
    return (update(tasks)..where(
          (taskTable) =>
              taskTable.parentId.isNull() &
              taskTable.isDone.equals(false) &
              taskTable.dueDay.isNotNull() &
              taskTable.dueDay.isSmallerThanValue(today.epochDay),
        ))
        .write(
          TasksCompanion.custom(
            dueDay: Variable(today.epochDay),
            rolledFrom: coalesce([tasks.rolledFrom, tasks.dueDay]),
            updatedAt: Variable(clock.now()),
          ),
        );
  }

  Stream<List<SearchProjection>> searchProjection() {
    final query = selectOnly(tasks)
      ..addColumns([
        tasks.id,
        tasks.parentId,
        tasks.searchKey,
        tasks.isDone,
        tasks.dueDay,
        tasks.categoryId,
      ]);

    return query.watch().map((rows) {
      return [
        for (final row in rows)
          SearchProjection(
            id: row.read(tasks.id)!,
            parentId: row.read(tasks.parentId),
            searchKey: row.read(tasks.searchKey)!,
            isDone: row.read(tasks.isDone)!,
            dueDay: row.read(tasks.dueDay),
            categoryId: row.read(tasks.categoryId),
          ),
      ];
    });
  }

  static final _listOrdering = <OrderClauseGenerator<$TasksTable>>[
    (taskTable) => OrderingTerm.asc(taskTable.isDone),
    (taskTable) =>
        OrderingTerm.asc(taskTable.dueMinute, nulls: NullsOrder.last),
    (taskTable) => OrderingTerm.asc(taskTable.sortOrder),
  ];
}
