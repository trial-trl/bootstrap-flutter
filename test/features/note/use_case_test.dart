import 'package:app/app/features/note/data/repository/memory_note.dart';
import 'package:app/app/features/note/domain/exception/note.dart';
import 'package:app/app/features/note/domain/use_case/add_note.dart';
import 'package:app/app/features/note/domain/use_case/get_notes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MemoryNoteRepository repository;
  var clock = DateTime(2026, 1, 1);

  setUp(() {
    clock = DateTime(2026, 1, 1);
    repository = MemoryNoteRepository(
      now: () => clock = clock.add(const Duration(minutes: 1)),
    );
  });

  group('AddNoteUseCase', () {
    test('keeps the text without the spaces around it', () async {
      final note = await AddNoteUseCase(repository: repository).run('  milk ');

      expect(note.text, 'milk');
    });

    test('refuses a blank text', () async {
      expect(
        AddNoteUseCase(repository: repository).run('   '),
        throwsA(isA<EmptyNoteException>()),
      );
      expect(await repository.getAll(), isEmpty);
    });
  });

  test('GetNotesUseCase lists the newest first', () async {
    final add = AddNoteUseCase(repository: repository);
    await add.run('first');
    await add.run('second');

    final notes = await GetNotesUseCase(repository: repository).run();

    expect(notes.map((n) => n.text), ['second', 'first']);
  });
}
