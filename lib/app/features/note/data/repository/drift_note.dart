import '../../../../database/database.dart';
import '../../domain/model/note.dart';
import '../../domain/repository/note.dart';
import '../../infra/drift/dao/note.dart';

/// The notes in the local database.
class DriftNoteRepository implements NoteRepository {
  DriftNoteRepository(AppDatabase database) : _dao = database.noteDao;

  final NoteDao _dao;

  @override
  Future<List<NoteModel>> getAll() async =>
      (await _dao.getAll()).map(_toModel).toList();

  @override
  Future<NoteModel> add(String text) async => _toModel(await _dao.insert(text));

  @override
  Future<void> remove(int id) => _dao.deleteById(id);

  NoteModel _toModel(NoteRow row) =>
      NoteModel(id: row.id, text: row.content, createdAt: row.createdAt);
}
