import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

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

    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _text,
              decoration: InputDecoration(
                labelText: 'New note',
                errorText: controller.emptyText ? 'Write something' : null,
                suffixIcon: IconButton(
                  tooltip: 'Add',
                  icon: const Icon(Icons.add),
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
    if (controller.isLoading && controller.notes.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.error != null) {
      return Center(child: Text('Could not load the notes'));
    }

    if (controller.notes.isEmpty) {
      return const Center(child: Text('No notes yet'));
    }

    return ListView.builder(
      itemCount: controller.notes.length,
      itemBuilder: (context, index) {
        final note = controller.notes[index];

        return ListTile(
          title: Text(note.text),
          trailing: IconButton(
            tooltip: 'Remove',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => controller.remove(note),
          ),
        );
      },
    );
  }
}
