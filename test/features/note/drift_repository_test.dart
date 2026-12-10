import 'package:app/app/database/database.dart';
import 'package:app/app/features/note/data/repository/drift_note.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late DriftNoteRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftNoteRepository(database);
  });

  tearDown(() => database.close());

  test('keeps, lists and removes the notes', () async {
    final milk = await repository.add('milk');
    await repository.add('bread');

    expect((await repository.getAll()).map((n) => n.text), ['milk', 'bread']);

    await repository.remove(milk.id);

    expect((await repository.getAll()).map((n) => n.text), ['bread']);
  });

  test('refuses a note without text in the table too', () async {
    expect(repository.add(''), throwsA(anything));
  });
}
