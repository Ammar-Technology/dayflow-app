import 'package:clock/clock.dart';
import 'package:dayflow/core/time/calendar_day.dart';
import 'package:uuid/uuid.dart';

final class Task {
  static const Object _noChange = Object();

  final String id;
  final String title;
  final String description;
  final String? parentId;
  final CalendarDay? dueDay;
  final int? dueMinute;
  final CalendarDay? rolledFrom;
  final String? categoryId;
  final bool isDone;
  final DateTime? completedAt;
  final double sortOrder;
  final String searchKey;
  final DateTime createdAt;
  final DateTime updatedAt;

  Task({
    required this.title,
    required this.sortOrder,
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    String? searchKey,
    this.description = '',
    this.isDone = false,
    this.parentId,
    this.dueDay,
    this.dueMinute,
    this.rolledFrom,
    this.categoryId,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? clock.now(),
       updatedAt = updatedAt ?? clock.now(),
       completedAt = isDone ? (completedAt ?? clock.now()) : null,
       searchKey =
           searchKey ?? '${title.toLowerCase()} ${description.toLowerCase()}';

  bool get isRoot => parentId == null;

  bool get isSubtask => parentId != null;

  Task copyWith({
    String? title,
    String? description,
    bool? isDone,
    double? sortOrder,
    String? searchKey,
    DateTime? updatedAt,
    Object? parentId = _noChange,
    Object? dueDay = _noChange,
    Object? dueMinute = _noChange,
    Object? rolledFrom = _noChange,
    Object? categoryId = _noChange,
    Object? completedAt = _noChange,
  }) {
    final newTitle = title ?? this.title;
    final newDescription = description ?? this.description;
    final newIsDone = isDone ?? this.isDone;

    return Task(
      id: id,
      createdAt: createdAt,
      title: newTitle,
      description: newDescription,
      isDone: newIsDone,
      sortOrder: sortOrder ?? this.sortOrder,
      parentId: _resolve(parentId, this.parentId),
      dueDay: _resolve(dueDay, this.dueDay),
      dueMinute: _resolve(dueMinute, this.dueMinute),
      rolledFrom: _resolve(rolledFrom, this.rolledFrom),
      categoryId: _resolve(categoryId, this.categoryId),
      completedAt: _resolveCompletedAt(
        newIsDone: newIsDone,
        completedAt: completedAt,
      ),
      searchKey:
          searchKey ??
          '${newTitle.toLowerCase()} ${newDescription.toLowerCase()}',
      updatedAt: updatedAt ?? clock.now(),
    );
  }

  static T? _resolve<T>(Object? value, T? current) {
    if (identical(value, _noChange)) {
      return current;
    }
    return value as T?;
  }

  DateTime? _resolveCompletedAt({
    required bool newIsDone,
    required Object? completedAt,
  }) {
    if (!newIsDone) {
      return null;
    }

    if (identical(completedAt, _noChange)) {
      return this.completedAt ?? clock.now();
    }

    return (completedAt as DateTime?) ?? clock.now();
  }
}
