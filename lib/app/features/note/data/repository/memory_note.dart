import '../../domain/model/note.dart';
import '../../domain/repository/note.dart';

/// The notes in memory, lost when the app closes: for tests, demos and the
/// screens built before the real source exists.
class MemoryNoteRepository implements NoteRepository {
  MemoryNoteRepository({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  final _notes = <NoteModel>[];
  var _nextId = 1;

  @override
  Future<List<NoteModel>> getAll() async => List.of(_notes);

  @override
  Future<NoteModel> add(String text) async {
    final note = NoteModel(id: _nextId++, text: text, createdAt: _now());
    _notes.add(note);

    return note;
  }

  @override
  Future<void> remove(int id) async => _notes.removeWhere((n) => n.id == id);
}
