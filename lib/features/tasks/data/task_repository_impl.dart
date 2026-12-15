import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:dayflow/core/time/calendar_day.dart';
import 'package:dayflow/database/app_database.dart';
import 'package:dayflow/database/daos/tasks_dao.dart';
import 'package:dayflow/features/tasks/data/task_mapper.dart';
import 'package:dayflow/features/tasks/domain/task.dart';
import 'package:dayflow/features/tasks/domain/task_repository.dart';
import 'package:dayflow/features/tasks/domain/task_rules.dart';
import 'package:drift/drift.dart';

final class TaskRepositoryImpl implements TaskRepository {
  final TasksDao _tasksDao;
  TaskRepositoryImpl(this._tasksDao);
  @override
  Future<Task?> add({
    required String title,
    String description = '',
    String? parentId,
    CalendarDay? dueDay,
    int? dueMinute,
    String? categoryId,
    required double sortOrder,
  }) async {
    if (TaskRules.isTitleValid(title)) {
      if (parentId != null &&
          (dueDay != null || dueMinute != null || categoryId != null)) {
        return null;
      }
      final task = Task(
        title: title,
        description: description,
        parentId: parentId,
        dueDay: dueDay,
        dueMinute: dueMinute,
        categoryId: categoryId,
        sortOrder: sortOrder,
      );
      await _tasksDao.into(_tasksDao.tasks).insert(TaskMapper.toDataBase(task));
      return task;
    } else {
      return null;
    }
  }

  @override
  Future<bool> update(
    String id, {
    String? title,
    String? description,
    String? categoryId,
  }) async {
    final TaskRow? task = await (_tasksDao.select(
      _tasksDao.tasks,
    )..where((taskTable) => taskTable.id.equals(id))).getSingleOrNull();
    if (task == null) {
      return false;
    }
    if (title != null && !TaskRules.isTitleValid(title)) {
      return false;
    }
    if (task.parentId != null && categoryId != null) {
      return false;
    }
    final current = TaskMapper.toDomain(task);
    var updatedTask = current.copyWith(title: title, description: description);
    if (categoryId != null) {
      updatedTask = updatedTask.copyWith(categoryId: categoryId);
    }

    final int updatedRows =
        await (_tasksDao.update(
          _tasksDao.tasks,
        )..where((taskTable) => taskTable.id.equals(id))).write(
          TasksCompanion(
            title: Value(updatedTask.title),
            description: Value(updatedTask.description),
            categoryId: Value(updatedTask.categoryId),
            searchKey: Value(updatedTask.searchKey),
            updatedAt: Value(updatedTask.updatedAt),
          ),
        );

    return updatedRows > 0;
  }

  @override
  Future<bool> setDone(String id, {required bool isDone}) async {
    final TaskRow? task = await (_tasksDao.select(
      _tasksDao.tasks,
    )..where((taskTable) => taskTable.id.equals(id))).getSingleOrNull();
    if (task == null) {
      return false;
    }

    final List<TaskRow> allTasks = await _tasksDao
        .select(_tasksDao.tasks)
        .get();

    final Map<String, String?> parentById = {};
    for (final TaskRow row in allTasks) {
      parentById[row.id] = row.parentId;
    }

    try {
      List<String> targetTasks = [];
      if (isDone) {
        targetTasks = TaskRules.idsToComplete(
          taskId: id,
          parentById: parentById,
        );
      } else {
        targetTasks = TaskRules.idsToReopen(taskId: id, parentById: parentById);
      }
      final now = clock.now();
      await _tasksDao.transaction(() async {
        for (final taskId in targetTasks) {
          await (_tasksDao.update(
            _tasksDao.tasks,
          )..where((taskTable) => taskTable.id.equals(taskId))).write(
            TasksCompanion(
              isDone: Value(isDone),
              updatedAt: Value(now),
              completedAt: isDone ? Value(now) : Value(null),
            ),
          );
        }
      });
    } catch (error, stackTrace) {
      debugPrint('setDone failed: $error');
      debugPrint('$stackTrace');
      return false;
    }
    return true;
  }

  @override
  Future<List<Task>?> remove(String id) async {
    final TaskRow? task = await (_tasksDao.select(
      _tasksDao.tasks,
    )..where((taskTable) => taskTable.id.equals(id))).getSingleOrNull();
    if (task == null) {
      return null;
    }

    final List<TaskRow> descendants = await _tasksDao.descendantsOf(id);
    final List<Task> removedTasks = [
      TaskMapper.toDomain(task),
      for (final descendant in descendants) TaskMapper.toDomain(descendant),
    ];

    await (_tasksDao.delete(
      _tasksDao.tasks,
    )..where((taskTable) => taskTable.id.equals(id))).go();

    return removedTasks;
  }

  @override
  Future<void> restore(List<Task> tasks) async {
    await _tasksDao.transaction(() async {
      for (final task in tasks) {
        await _tasksDao
            .into(_tasksDao.tasks)
            .insert(TaskMapper.toDataBase(task));
      }
    });
  }

  @override
  Future<bool> move(
    String id, {
    Object? newParentId = TaskRepository.noParentChange,
    CalendarDay? dueDay,
    double? sortOrder,
  }) async {
    final TaskRow? task = await (_tasksDao.select(
      _tasksDao.tasks,
    )..where((taskTable) => taskTable.id.equals(id))).getSingleOrNull();
    if (task == null) {
      return false;
    }

    final bool parentChanged = !identical(
      newParentId,
      TaskRepository.noParentChange,
    );
    if (parentChanged && newParentId != null && newParentId is! String) {
      return false;
    }

    final String? nextParentId = parentChanged
        ? newParentId as String?
        : task.parentId;

    if (parentChanged && nextParentId != null) {
      final TaskRow? newParent =
          await (_tasksDao.select(_tasksDao.tasks)
                ..where((taskTable) => taskTable.id.equals(nextParentId)))
              .getSingleOrNull();
      if (newParent == null) {
        return false;
      }

      final List<TaskRow> allTasks = await _tasksDao
          .select(_tasksDao.tasks)
          .get();
      final Map<String, String?> parentById = {};
      for (final TaskRow row in allTasks) {
        parentById[row.id] = row.parentId;
      }
      if (TaskRules.wouldCreateCycle(
        taskId: id,
        newParentId: nextParentId,
        parentById: parentById,
      )) {
        return false;
      }
    }

    final bool willBeSubtask = nextParentId != null;
    if (willBeSubtask && dueDay != null) {
      return false;
    }

    final int updatedRows =
        await (_tasksDao.update(
          _tasksDao.tasks,
        )..where((taskTable) => taskTable.id.equals(id))).write(
          TasksCompanion(
            parentId: parentChanged
                ? Value(nextParentId)
                : const Value.absent(),
            dueDay: willBeSubtask
                ? const Value(null)
                : dueDay != null
                ? Value(dueDay.epochDay)
                : const Value.absent(),
            dueMinute: willBeSubtask ? const Value(null) : const Value.absent(),
            rolledFrom: willBeSubtask || dueDay != null
                ? const Value(null)
                : const Value.absent(),
            categoryId: willBeSubtask
                ? const Value(null)
                : const Value.absent(),
            sortOrder: sortOrder != null
                ? Value(sortOrder)
                : const Value.absent(),
            updatedAt: Value(clock.now()),
          ),
        );
    return updatedRows > 0;
  }

  @override
  Future<bool> reorder({required String id, required double sortOrder}) async {
    final TaskRow? task = await (_tasksDao.select(
      _tasksDao.tasks,
    )..where((taskTable) => taskTable.id.equals(id))).getSingleOrNull();
    if (task == null) {
      return false;
    }
    final int updatedRows =
        await (_tasksDao.update(
          _tasksDao.tasks,
        )..where((taskTable) => taskTable.id.equals(id))).write(
          TasksCompanion(
            sortOrder: Value(sortOrder),
            updatedAt: Value(clock.now()),
          ),
        );
    return updatedRows > 0;
  }
}
