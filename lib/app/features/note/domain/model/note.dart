import 'package:dart_mappable/dart_mappable.dart';

part 'generated/note.mapper.dart';

@MappableClass()
class NoteModel with NoteModelMappable {
  final int id;
  final String text;
  final DateTime createdAt;

  const NoteModel({
    required this.id,
    required this.text,
    required this.createdAt,
  });
}
