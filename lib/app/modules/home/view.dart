import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../../i18n/i18n.dart';
import '../../features/note/routes.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final i18n = I18n.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(i18n.home.title)),
      body: ListView(
        children: [
          ListTile(
            leading: const DsIcon(Symbols.sticky_note_2_rounded),
            title: Text(i18n.note.title),
            onTap: () => context.pushNamed(NoteRoutes.list),
          ),
        ],
      ),
    );
  }
}
