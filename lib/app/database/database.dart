import 'package:drift/drift.dart';

import '../features/note/infra/drift/dao/note.dart';
import '../features/note/infra/drift/entity/note.dart';

part 'generated/database.g.dart';

/// The local database. A new table goes in `tables` and its DAO in `daos`.
///
/// A change of schema: raise [schemaVersion] and run `yarn db:migrate`. It
/// keeps the snapshot of each version in `drift_schemas/` (versioned, never
/// deleted), writes `database.steps.dart` with the steps between them and
/// the tests of each migration in `test/drift/`. From the second version on,
/// the upgrade goes through the generated `stepByStep`:
///
/// ```dart
/// import 'database.steps.dart';
///
/// onUpgrade: stepByStep(
///   from1To2: (m, schema) => m.addColumn(schema.note, schema.note.pinned),
/// ),
/// ```
@DriftDatabase(tables: [NoteEntity], daos: [NoteDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }
}
