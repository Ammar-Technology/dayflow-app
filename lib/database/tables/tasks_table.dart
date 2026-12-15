import 'package:drift/drift.dart';
import 'package:dayflow/database/tables/categories_table.dart';

@DataClassName('TaskRow')
@TableIndex(name: 'idx_tasks_day', columns: {#dueDay, #isDone})
@TableIndex(name: 'idx_tasks_parent', columns: {#parentId, #sortOrder})
@TableIndex(name: 'idx_tasks_cat', columns: {#categoryId})
class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get parentId =>
      text().references(Tasks, #id, onDelete: KeyAction.cascade).nullable()();
  IntColumn get dueDay => integer().nullable()();
  IntColumn get dueMinute => integer().nullable()();
  IntColumn get rolledFrom => integer().nullable()();
  TextColumn get categoryId => text()
      .references(Categories, #id, onDelete: KeyAction.setNull)
      .nullable()();
  BoolColumn get isDone => boolean().withDefault(const Constant(false))();
  DateTimeColumn get completedAt => dateTime().nullable()();
  RealColumn get sortOrder => real()();
  TextColumn get searchKey => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
