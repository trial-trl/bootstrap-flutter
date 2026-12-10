import 'package:flutter_modular/flutter_modular.dart';

import '../features/note/module.dart';
import 'core_module.dart';
import 'home/view.dart';

Module createAppModule({Module? core}) {
  return createModule(
    register: (c) {
      c
        ..module(core ?? coreModule)
        ..route('/', child: (context, state) => const HomeView())
        ..module(noteModule);
    },
  );
}

final appModule = createAppModule();
