import 'package:dayflow/database/daos/tasks_dao.dart';
import 'package:dayflow/database/tables/categories_table.dart';
import 'package:dayflow/database/tables/tasks_table.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Tasks, Categories], daos: [TasksDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'app_db'));

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    beforeOpen: (details) async {
      // SQLite foreign keys are off unless enabled per connection.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
