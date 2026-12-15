import 'package:dayflow/core/time/calendar_day.dart';
import 'package:dayflow/database/app_database.dart';
import 'package:dayflow/features/tasks/data/task_mapper.dart';
import 'package:dayflow/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';

final createdAt = DateTime.utc(2026, 1, 1, 8);
final updatedAt = DateTime.utc(2026, 1, 2, 9);
final completedAt = DateTime.utc(2026, 1, 3, 10);

void expectSameTask(Task actual, Task expected) {
  expect(actual.id, expected.id);
  expect(actual.title, expected.title);
  expect(actual.description, expected.description);
  expect(actual.parentId, expected.parentId);
  expect(actual.dueDay, expected.dueDay);
  expect(actual.dueMinute, expected.dueMinute);
  expect(actual.rolledFrom, expected.rolledFrom);
  expect(actual.categoryId, expected.categoryId);
  expect(actual.isDone, expected.isDone);
  expect(actual.completedAt, expected.completedAt);
  expect(actual.sortOrder, expected.sortOrder);
  expect(actual.searchKey, expected.searchKey);
  expect(actual.createdAt, expected.createdAt);
  expect(actual.updatedAt, expected.updatedAt);
}

void main() {
  group('TaskMapper', () {
    test('round-trips a full row through domain and back', () {
      final task = Task(
        id: 'task-1',
        title: 'Standup',
        description: 'Daily',
        dueDay: const CalendarDay(100),
        dueMinute: 540,
        rolledFrom: const CalendarDay(98),
        categoryId: 'work',
        isDone: true,
        completedAt: completedAt,
        sortOrder: 2.5,
        searchKey: 'standup daily',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      final row = TaskMapper.toDataBase(task);
      final restored = TaskMapper.toDomain(row);

      expectSameTask(restored, task);
      expect(row.dueDay, 100);
      expect(row.rolledFrom, 98);
    });

    test('keeps empty dueDay and rolledFrom as null in both directions', () {
      final task = Task(
        id: 'task-2',
        title: 'Inbox',
        sortOrder: 1,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      final row = TaskMapper.toDataBase(task);
      final restored = TaskMapper.toDomain(row);

      expect(row.dueDay, null);
      expect(row.rolledFrom, null);
      expect(restored.dueDay, null);
      expect(restored.rolledFrom, null);
    });

    test('keeps completedAt when present and null when absent', () {
      final done = Task(
        id: 'done',
        title: 'Done',
        isDone: true,
        completedAt: completedAt,
        sortOrder: 1,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
      final open = Task(
        id: 'open',
        title: 'Open',
        sortOrder: 1,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      expect(
        TaskMapper.toDomain(TaskMapper.toDataBase(done)).completedAt,
        completedAt,
      );
      expect(
        TaskMapper.toDomain(TaskMapper.toDataBase(open)).completedAt,
        null,
      );
    });

    test('keeps a subtask without day or category after mapping', () {
      final row = TaskRow(
        id: 'child',
        title: 'Child',
        description: '',
        parentId: 'parent',
        dueDay: null,
        dueMinute: null,
        rolledFrom: null,
        categoryId: null,
        isDone: false,
        completedAt: null,
        sortOrder: 1,
        searchKey: 'child ',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      final task = TaskMapper.toDomain(row);
      final mappedBack = TaskMapper.toDataBase(task);

      expect(task.parentId, 'parent');
      expect(task.dueDay, null);
      expect(task.categoryId, null);
      expect(mappedBack.parentId, 'parent');
      expect(mappedBack.dueDay, null);
      expect(mappedBack.categoryId, null);
    });
  });
}
