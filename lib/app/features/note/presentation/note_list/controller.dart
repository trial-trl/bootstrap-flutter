import 'package:flutter/foundation.dart';

import '../../domain/exception/note.dart';
import '../../domain/model/note.dart';
import '../../domain/use_case/add_note.dart';
import '../../domain/use_case/get_notes.dart';
import '../../domain/use_case/remove_note.dart';

/// The state of the list of notes: built with the page (`provide` of the
/// route) and disposed when it leaves.
class NoteListController extends ChangeNotifier {
  NoteListController({
    required this.getNotes,
    required this.addNote,
    required this.removeNote,
  }) {
    load();
  }

  final GetNotesUseCase getNotes;
  final AddNoteUseCase addNote;
  final RemoveNoteUseCase removeNote;

  List<NoteModel> notes = const [];
  bool isLoading = true;
  Object? error;

  /// Whether the last text sent was blank.
  bool emptyText = false;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      notes = await getNotes.run();
    } catch (e) {
      error = e;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Whether the note was added.
  Future<bool> add(String text) async {
    try {
      await addNote.run(text);
      emptyText = false;
    } on EmptyNoteException {
      emptyText = true;
      notifyListeners();
      return false;
    }

    await load();
    return true;
  }

  Future<void> remove(NoteModel note) async {
    await removeNote.run(note.id);
    await load();
  }
}
