import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import 'package:work_helper/core/core.dart';
import 'package:work_helper/features/notes/notes.dart';

@RoutePage()
final class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

final class _NotesPageState extends State<NotesPage> {
  late final NotesVm vm = sl<NotesVm>();
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Заметки')),
      body: AdaptivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SearchField(controller: searchController, hintText: 'Поиск по заметкам', onChanged: vm.setQuery),
            const SizedBox(height: 12),
            Expanded(
              child: ValueListenableBuilder<List<Note>>(
                valueListenable: vm.visible,
                builder: (context, notes, _) {
                  if (notes.isEmpty) return const Center(child: Text('Пусто. Создай первую заметку.'));
                  return ListView.separated(
                    itemCount: notes.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final n = notes[i];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          leading: IconButton(
                            tooltip: n.isPinned ? 'Открепить' : 'Закрепить',
                            onPressed: () => vm.togglePin(n),
                            icon: Icon(n.isPinned ? Icons.push_pin : Icons.push_pin_outlined),
                          ),
                          title: Text(
                            n.title.isEmpty ? 'Без названия' : n.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            n.hasChecklist ? '${n.checklist.where((e) => e.isDone).length}/${n.checklist.length} выполнено' : n.body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(DateTimeUtils.yMd(n.createdAt)),
                          onLongPress: () => _confirmDeleteNote(context, vm, n),
                          onTap: n.hasChecklist ? () => _showChecklist(context, vm, n) : null,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddNote(context, vm),
        icon: const Icon(Icons.add),
        label: const Text('Добавить'),
      ),
    );
  }
}

enum _NoteKind { text, checklist }

Future<void> _showAddNote(BuildContext context, NotesVm vm) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _AddNoteSheet(vm: vm),
  );
}

final class _AddNoteSheet extends StatefulWidget {
  const _AddNoteSheet({required this.vm});

  final NotesVm vm;

  @override
  State<_AddNoteSheet> createState() => _AddNoteSheetState();
}

final class _AddNoteSheetState extends State<_AddNoteSheet> {
  final ValueNotifier<_NoteKind> kind = ValueNotifier(_NoteKind.text);
  final TextEditingController titleCtrl = TextEditingController();
  final TextEditingController bodyCtrl = TextEditingController();
  final ValueNotifier<List<TextEditingController>> itemCtrls = ValueNotifier([TextEditingController()]);

  @override
  void dispose() {
    kind.dispose();
    titleCtrl.dispose();
    bodyCtrl.dispose();
    for (final c in itemCtrls.value) {
      c.dispose();
    }
    itemCtrls.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.only(left: 16, right: 16, top: 8, bottom: bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Новая заметка', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: 'Заголовок')),
          const SizedBox(height: 12),
          ValueListenableBuilder<_NoteKind>(
            valueListenable: kind,
            builder: (context, k, _) {
              return SegmentedButton<_NoteKind>(
                segments: const [
                  ButtonSegment(value: _NoteKind.text, label: Text('Текст')),
                  ButtonSegment(value: _NoteKind.checklist, label: Text('Чек-лист')),
                ],
                selected: {k},
                onSelectionChanged: (s) => kind.value = s.first,
              );
            },
          ),
          const SizedBox(height: 12),
          ValueListenableBuilder<_NoteKind>(
            valueListenable: kind,
            builder: (context, k, _) {
              if (k == _NoteKind.text) {
                return TextField(
                  controller: bodyCtrl,
                  maxLines: 6,
                  decoration: const InputDecoration(hintText: 'Текст заметки'),
                );
              }
              return ValueListenableBuilder<List<TextEditingController>>(
                valueListenable: itemCtrls,
                builder: (context, ctrls, _) {
                  return Column(
                    children: [
                      for (int i = 0; i < ctrls.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: ctrls[i],
                                  decoration: InputDecoration(hintText: 'Пункт ${i + 1}'),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Удалить',
                                onPressed: ctrls.length <= 1
                                    ? null
                                    : () {
                                        final next = [...ctrls];
                                        final removed = next.removeAt(i);
                                        removed.dispose();
                                        itemCtrls.value = next;
                                      },
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                            ],
                          ),
                        ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => itemCtrls.value = [...ctrls, TextEditingController()],
                          icon: const Icon(Icons.add),
                          label: const Text('Добавить пункт'),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () async {
              if (kind.value == _NoteKind.text) {
                await widget.vm.addText(title: titleCtrl.text, body: bodyCtrl.text);
              } else {
                final items = itemCtrls.value.map((c) => c.text).toList(growable: false);
                await widget.vm.addChecklist(title: titleCtrl.text, items: items);
              }
              if (context.mounted) Navigator.of(context).pop();
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }
}

Future<void> _showChecklist(BuildContext context, NotesVm vm, Note note) async {
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(note.title.isEmpty ? 'Чек-лист' : note.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            for (int i = 0; i < note.checklist.length; i++)
              CheckboxListTile(
                value: note.checklist[i].isDone,
                onChanged: (_) => vm.toggleChecklist(note, i),
                title: Text(note.checklist[i].text),
                controlAffinity: ListTileControlAffinity.leading,
              ),
          ],
        ),
      );
    },
  );
}

Future<void> _confirmDeleteNote(BuildContext context, NotesVm vm, Note n) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Удалить заметку?'),
        content: Text(n.title.isEmpty ? 'Без названия' : n.title),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Удалить')),
        ],
      );
    },
  );
  if (ok == true) {
    await vm.delete(n);
  }
}

