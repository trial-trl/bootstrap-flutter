import 'package:flutter_modular/flutter_modular.dart';

/// The dependencies shared by every feature (database, HTTP client,
/// session...): a module without a path, owned by the root and never
/// disposed. A feature's own bind of the same type wins over these.
final coreModule = createModule(register: (c) {});
