import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../shared/env.dart';
import '../database/connection.dart';
import '../database/database.dart';
import '../shared/http/http_client.dart';

/// The dependencies shared by every feature (database, HTTP client,
/// session...): a module without a path, owned by the root and never
/// disposed. A feature's own bind of the same type wins over these.
///
/// The tests build it with their own sources (a database in memory).
Module createCoreModule({
  QueryExecutor Function() openDatabase = openConnection,
}) {
  return createModule(
    register: (c) {
      c
        ..addSingleton<AppDatabase>(() => AppDatabase(openDatabase()))
        ..addLazySingleton<Dio>(() => createHttpClient(baseUrl: Env.apiUrl));
    },
  );
}

final coreModule = createCoreModule();
