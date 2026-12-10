import 'package:flutter_modular/flutter_modular.dart';

import '../features/note/module.dart';
import 'core_module.dart';
import 'home/view.dart';

final appModule = createModule(
  register: (c) {
    c
      ..module(coreModule)
      ..route('/', child: (context, state) => const HomeView())
      ..module(noteModule);
  },
);
