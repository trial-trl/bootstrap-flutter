import '../model/note.dart';

/// Where the notes are kept: the contract of the domain, with one
/// implementation per data source in `data/repository/`.
abstract interface class NoteRepository {
  Future<List<NoteModel>> getAll();

  Future<NoteModel> add(String text);

  Future<void> remove(int id);
}
