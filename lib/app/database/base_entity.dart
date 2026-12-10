import 'package:drift/drift.dart';

/// The columns of every table: the id and when the row was created and last
/// changed. A table of the app extends it and names its table.
abstract class BaseEntity extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
