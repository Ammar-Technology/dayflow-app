import 'dart:io';

import 'package:dayflow/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_database.dart';

final fixedTime = DateTime.utc(2026, 1, 1);

void main() {
  late AppDatabase db;

  void openMemoryDatabase() {
    setUp(() {
      db = openTestDatabase();
    });
  }

  group('open and schema version', () {
    openMemoryDatabase();

    test('schemaVersion is 1', () {
      expect(db.schemaVersion, 1);
    });

    test('first open sets user_version to 1', () async {
      expect(await pragmaInt(db, 'user_version'), 1);
    });

    test('tasksDao is attached and can read a newly inserted row', () async {
      await insertTask(db, id: 'task-1');

      final row = await (db.tasksDao.select(
        db.tasks,
      )..where((task) => task.id.equals('task-1'))).getSingle();

      expect(row.id, 'task-1');
      expect(row.title, 'task-1');
    });
  });

  group('tables', () {
    openMemoryDatabase();

    test('creates the tasks table', () async {
      expect(await schemaNames(db, type: 'table'), contains('tasks'));
    });

    test('creates the categories table', () async {
      expect(await schemaNames(db, type: 'table'), contains('categories'));
    });
  });

  group('indexes', () {
    openMemoryDatabase();

    test('creates idx_tasks_day', () async {
      expect(await schemaNames(db, type: 'index'), contains('idx_tasks_day'));
    });

    test('creates idx_tasks_parent', () async {
      expect(
        await schemaNames(db, type: 'index'),
        contains('idx_tasks_parent'),
      );
    });

    test('creates idx_tasks_cat', () async {
      expect(await schemaNames(db, type: 'index'), contains('idx_tasks_cat'));
    });

    test('idx_tasks_day indexes due_day then is_done', () async {
      final rows = await db
          .customSelect('PRAGMA index_info(idx_tasks_day)')
          .get();
      final columns = [for (final row in rows) row.read<String>('name')];

      expect(columns, ['due_day', 'is_done']);
    });
  });

  group('foreign keys', () {
    openMemoryDatabase();

    test('enables foreign keys after opening the connection', () async {
      expect(await pragmaInt(db, 'foreign_keys'), 1);
    });
  });

  group('tasks constraints', () {
    openMemoryDatabase();

    test('rejects a duplicate task id', () async {
      await insertTask(db, id: 'same');

      await expectLater(insertTask(db, id: 'same'), throwsA(anything));
      expect(await taskCount(db), 1);
    });

    test('rejects a child whose parent does not exist', () async {
      await expectLater(
        insertTask(db, id: 'child', parentId: 'missing-parent'),
        throwsA(anything),
      );
      expect(await taskCount(db), 0);
    });

    test('rejects a task whose category does not exist', () async {
      await expectLater(
        insertTask(db, id: 'task-1', categoryId: 'missing-category'),
        throwsA(anything),
      );
      expect(await taskCount(db), 0);
    });

    test('deleting a parent cascades to its children', () async {
      await insertTask(db, id: 'parent');
      await insertTask(db, id: 'child', parentId: 'parent');

      await (db.delete(
        db.tasks,
      )..where((task) => task.id.equals('parent'))).go();

      expect(await taskCount(db), 0);
    });

    test('deleting a category sets task categoryId to null', () async {
      await insertCategory(db, id: 'work', name: 'Work');
      await insertTask(db, id: 'task-1', categoryId: 'work');

      await (db.delete(
        db.categories,
      )..where((category) => category.id.equals('work'))).go();

      final row = await (db.select(
        db.tasks,
      )..where((task) => task.id.equals('task-1'))).getSingle();
      expect(row.categoryId, null);
    });

    test('defaults description to an empty string when omitted', () async {
      await insertTask(db, id: 'task-1');

      final row = await (db.select(
        db.tasks,
      )..where((task) => task.id.equals('task-1'))).getSingle();
      expect(row.description, '');
    });

    test('defaults isDone to false when omitted', () async {
      await insertTask(db, id: 'task-1');

      final row = await (db.select(
        db.tasks,
      )..where((task) => task.id.equals('task-1'))).getSingle();
      expect(row.isDone, isFalse);
    });

    test('rejects a raw insert that omits title', () async {
      await expectLater(
        db.customStatement('''
          INSERT INTO tasks (
            id, sort_order, search_key, created_at, updated_at
          ) VALUES ('raw', 1, 'raw', 0, 0)
          '''),
        throwsA(anything),
      );
      expect(await taskCount(db), 0);
    });
  });

  group('categories constraints', () {
    openMemoryDatabase();

    test('rejects a duplicate category id', () async {
      await insertCategory(db, id: 'work', name: 'Work');

      await expectLater(
        insertCategory(db, id: 'work', name: 'Office'),
        throwsA(anything),
      );
      expect(await categoryCount(db), 1);
    });

    test('rejects a duplicate category name', () async {
      await insertCategory(db, id: 'work', name: 'Work');

      await expectLater(
        insertCategory(db, id: 'office', name: 'Work'),
        throwsA(anything),
      );
      expect(await categoryCount(db), 1);
    });
  });

  group('migration template', () {
    test('keeps version-1 file data after close and reopen', () async {
      final file = await openTempDatabaseFile();
      final first = AppDatabase.forTesting(NativeDatabase(file));
      await insertTask(first, id: 'kept');
      await first.close();

      final second = AppDatabase.forTesting(NativeDatabase(file));
      addTearDown(second.close);

      final row = await (second.select(
        second.tasks,
      )..where((task) => task.id.equals('kept'))).getSingle();
      expect(row.id, 'kept');
    });

    test('reopening an existing database does not drop tables', () async {
      final file = await openTempDatabaseFile();
      final first = AppDatabase.forTesting(NativeDatabase(file));
      await first.customSelect('SELECT 1').get();
      await first.close();

      final second = AppDatabase.forTesting(NativeDatabase(file));
      addTearDown(second.close);

      final tables = await schemaNames(second, type: 'table');
      expect(tables, containsAll(['tasks', 'categories']));
    });

    test('keeps schemaVersion and user_version at 1 after reopen', () async {
      final file = await openTempDatabaseFile();
      final first = AppDatabase.forTesting(NativeDatabase(file));
      await first.customSelect('SELECT 1').get();
      await first.close();

      final second = AppDatabase.forTesting(NativeDatabase(file));
      addTearDown(second.close);

      expect(second.schemaVersion, 1);
      expect(await pragmaInt(second, 'user_version'), 1);
    });

    test('reopening an existing database does not wipe stored rows', () async {
      final file = await openTempDatabaseFile();
      final first = AppDatabase.forTesting(NativeDatabase(file));
      await insertTask(first, id: 'one');
      await insertTask(first, id: 'two');
      await first.close();

      final second = AppDatabase.forTesting(NativeDatabase(file));
      addTearDown(second.close);

      expect(await taskCount(second), 2);
    });
  });
}

Future<void> insertTask(
  AppDatabase db, {
  required String id,
  String? parentId,
  String? categoryId,
}) {
  return db
      .into(db.tasks)
      .insert(
        TasksCompanion.insert(
          id: id,
          title: id,
          sortOrder: 1,
          searchKey: id,
          createdAt: fixedTime,
          updatedAt: fixedTime,
          parentId: Value(parentId),
          categoryId: Value(categoryId),
        ),
      );
}

Future<void> insertCategory(
  AppDatabase db, {
  required String id,
  required String name,
}) {
  return db
      .into(db.categories)
      .insert(
        CategoriesCompanion.insert(id: id, name: name, color: 1, sortOrder: 0),
      );
}

Future<List<String>> schemaNames(AppDatabase db, {required String type}) async {
  final rows = await db
      .customSelect(
        'SELECT name FROM sqlite_master WHERE type = ?',
        variables: [Variable<String>(type)],
      )
      .get();
  return [for (final row in rows) row.read<String>('name')];
}

Future<int> pragmaInt(AppDatabase db, String pragma) async {
  final row = await db.customSelect('PRAGMA $pragma').getSingle();
  return row.data.values.first as int;
}

Future<int> taskCount(AppDatabase db) async {
  final rows = await db.select(db.tasks).get();
  return rows.length;
}

Future<int> categoryCount(AppDatabase db) async {
  final rows = await db.select(db.categories).get();
  return rows.length;
}

Future<File> openTempDatabaseFile() async {
  final dir = await Directory.systemTemp.createTemp('dayflow_db_');
  addTearDown(() async {
    if (dir.existsSync()) {
      await dir.delete(recursive: true);
    }
  });
  return File('${dir.path}/app.sqlite');
}
