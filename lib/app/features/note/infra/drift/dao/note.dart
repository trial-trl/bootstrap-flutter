import 'package:drift/drift.dart';

import '../../../../../database/database.dart';
import '../entity/note.dart';

part 'generated/note.g.dart';

/// The queries of the notes: SQL only, no rule of the domain.
@DriftAccessor(tables: [NoteEntity])
class NoteDao extends DatabaseAccessor<AppDatabase> with _$NoteDaoMixin {
  NoteDao(super.attachedDatabase);

  Future<List<NoteRow>> getAll() => select(noteEntity).get();

  Future<NoteRow> insert(String text) => into(
    noteEntity,
  ).insertReturning(NoteEntityCompanion.insert(content: text));

  Future<int> deleteById(int id) =>
      (delete(noteEntity)..where((n) => n.id.equals(id))).go();
}
