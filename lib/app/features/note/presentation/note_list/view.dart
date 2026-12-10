import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../../../../i18n/i18n.dart';
import 'controller.dart';

class NoteListView extends StatefulWidget {
  const NoteListView({super.key});

  @override
  State<NoteListView> createState() => _NoteListViewState();
}

class _NoteListViewState extends State<NoteListView> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _add(NoteListController controller) async {
    if (await controller.add(_text.text)) _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<NoteListController>();
    final i18n = I18n.of(context);
    final labels = i18n.note.list;

    return Scaffold(
      appBar: AppBar(title: Text(i18n.note.title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _text,
              decoration: InputDecoration(
                labelText: labels.newNote,
                helperText: labels.count(controller.notes.length),
                errorText: controller.emptyText ? labels.emptyText : null,
                suffixIcon: IconButton(
                  tooltip: i18n.common.add,
                  icon: const DsIcon(Symbols.add_rounded),
                  onPressed: () => _add(controller),
                ),
              ),
              onSubmitted: (_) => _add(controller),
            ),
          ),
          Expanded(child: _NoteList(controller: controller)),
        ],
      ),
    );
  }
}

class _NoteList extends StatelessWidget {
  const _NoteList({required this.controller});

  final NoteListController controller;

  @override
  Widget build(BuildContext context) {
    final i18n = I18n.of(context);

    if (controller.isLoading && controller.notes.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.error != null) {
      return Center(child: Text(i18n.common.loadFailed));
    }

    if (controller.notes.isEmpty) {
      return Center(child: Text(i18n.note.list.empty));
    }

    return ListView.builder(
      itemCount: controller.notes.length,
      itemBuilder: (context, index) {
        final note = controller.notes[index];

        return ListTile(
          title: Text(note.text),
          trailing: IconButton(
            tooltip: i18n.common.remove,
            icon: const DsIcon(Symbols.delete_rounded),
            onPressed: () => controller.remove(note),
          ),
        );
      },
    );
  }
}
