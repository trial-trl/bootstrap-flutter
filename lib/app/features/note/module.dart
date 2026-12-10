import 'package:flutter_modular/flutter_modular.dart';

import 'data/repository/memory_note.dart';
import 'domain/repository/note.dart';
import 'domain/use_case/add_note.dart';
import 'domain/use_case/get_notes.dart';
import 'domain/use_case/remove_note.dart';
import 'presentation/note_list/controller.dart';
import 'presentation/note_list/view.dart';
import 'routes.dart';

/// The notes: a feature module, bound when its first route opens and
/// disposed when the last one leaves.
final noteModule = createModule(
  path: NoteRoutes.base,
  register: (c) {
    c
      ..addLazySingleton<NoteRepository>(MemoryNoteRepository.new)
      ..add<GetNotesUseCase>(GetNotesUseCase.new)
      ..add<AddNoteUseCase>(AddNoteUseCase.new)
      ..add<RemoveNoteUseCase>(RemoveNoteUseCase.new)
      ..route(
        '/',
        provide: (s) =>
            s.addChangeNotifier<NoteListController>(NoteListController.new),
        child: (context, state) => const NoteListView(),
      );
  },
);
