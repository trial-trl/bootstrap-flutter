import '../repository/note.dart';

class RemoveNoteUseCase {
  final NoteRepository repository;

  RemoveNoteUseCase({required this.repository});

  Future<void> run(int id) => repository.remove(id);
}
