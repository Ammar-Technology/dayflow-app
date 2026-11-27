import 'package:dayflow/database/tables/tasks_table.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart'; 

@DriftDatabase(tables: [Tasks]) // use Tasks table

class AppDatabase extends _$AppDatabase {

  AppDatabase() : super(driftDatabase(name: 'app_db'));

  @override
  int get schemaVersion => 1;
}