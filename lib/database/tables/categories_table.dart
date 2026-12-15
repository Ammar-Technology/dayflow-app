import 'package:drift/drift.dart';

@DataClassName('CategoryRow')
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().unique()();
  IntColumn get color => integer()();
  RealColumn get sortOrder => real()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
