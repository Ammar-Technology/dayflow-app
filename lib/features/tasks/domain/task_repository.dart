import 'package:dayflow/core/time/calendar_day.dart';
import 'package:dayflow/features/tasks/domain/task.dart';

abstract class TaskRepository {
  Future<Task?> add({
    required String title,
    String description,
    String? parentId,
    CalendarDay? dueDay,
    int? dueMinute,
    String? categoryId,
    required double sortOrder,
  });

  Future<bool> update(
    String id, {
    String? title,
    String? description,
    String? categoryId,
  });

  Future<bool> setDone(String id, {required bool isDone});

  Future<List<Task>?> remove(String id);

  Future<void> restore(List<Task> tasks);

  static const Object noParentChange = Object();

  Future<bool> move(
    String id, {
    Object? newParentId = noParentChange,
    CalendarDay? dueDay,
    double? sortOrder,
  });

  Future<bool> reorder({required String id, required double sortOrder});
}
