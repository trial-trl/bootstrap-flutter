import '../exception/note.dart';
import '../model/note.dart';
import '../repository/note.dart';

class AddNoteUseCase {
  final NoteRepository repository;

  AddNoteUseCase({required this.repository});

  /// The text without the spaces around it; a blank one is refused.
  Future<NoteModel> run(String text) async {
    final trimmed = text.trim();

    if (trimmed.isEmpty) throw const EmptyNoteException();

    return repository.add(trimmed);
  }
}
