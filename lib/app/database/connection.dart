import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

/// The file of the database: `app.sqlite` in the documents folder of the
/// app; on the web, SQLite in WASM, kept by the browser (OPFS or IndexedDB),
/// with `web/sqlite3.wasm` and `web/drift_worker.js`
/// (`sh scripts/build/drift_web.sh` brings them in the versions of the
/// pubspec.lock).
QueryExecutor openConnection({String name = 'app'}) {
  return driftDatabase(
    name: name,
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );
}
