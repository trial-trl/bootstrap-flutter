import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../features/note/routes.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('App')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.sticky_note_2_outlined),
            title: const Text('Notes'),
            onTap: () => context.pushNamed(NoteRoutes.list),
          ),
        ],
      ),
    );
  }
}
