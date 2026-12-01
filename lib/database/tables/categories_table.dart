import 'package:drift/drift.dart';

/// Minimal categories schema so tasks.category_id can reference it.
@DataClassName('CategoryRow')
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().unique()();
  IntColumn get color => integer()();
  RealColumn get sortOrder => real()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
