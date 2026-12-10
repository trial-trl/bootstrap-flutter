import '../model/note.dart';
import '../repository/note.dart';

class GetNotesUseCase {
  final NoteRepository repository;

  GetNotesUseCase({required this.repository});

  /// The newest first.
  Future<List<NoteModel>> run() async {
    final notes = await repository.getAll();

    return notes..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}
