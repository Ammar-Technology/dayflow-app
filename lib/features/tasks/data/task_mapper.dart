import 'package:dayflow/database/app_database.dart';
import 'package:dayflow/features/tasks/domain/task.dart';
import 'package:dayflow/core/time/calendar_day.dart';

final class TaskMapper {
  const TaskMapper._();

  static Task toDomain(TaskRow row) {
    return Task(
      id: row.id,
      title: row.title,
      description: row.description,
      parentId: row.parentId,
      dueDay: row.dueDay == null ? null : CalendarDay(row.dueDay!),
      dueMinute: row.dueMinute,
      rolledFrom: row.rolledFrom == null ? null : CalendarDay(row.rolledFrom!),
      categoryId: row.categoryId,
      isDone: row.isDone,
      completedAt: row.completedAt,
      sortOrder: row.sortOrder,
      searchKey: row.searchKey,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  static TaskRow toDataBase(Task task) {
    return TaskRow(
      id: task.id,
      title: task.title,
      description: task.description,
      parentId: task.parentId,
      dueDay: task.dueDay?.epochDay,
      dueMinute: task.dueMinute,
      rolledFrom: task.rolledFrom?.epochDay,
      categoryId: task.categoryId,
      isDone: task.isDone,
      completedAt: task.completedAt,
      sortOrder: task.sortOrder,
      searchKey: task.searchKey,
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
    );
  }
}
