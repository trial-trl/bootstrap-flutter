import 'package:drift/drift.dart';

import '../../../../../database/base_entity.dart';

@DataClassName('NoteRow')
class NoteEntity extends BaseEntity {
  @override
  String get tableName => 'note';

  // not `text`: the getter would hide the builder `text()` of the table
  TextColumn get content => text().withLength(min: 1)();
}
