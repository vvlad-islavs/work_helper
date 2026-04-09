import 'dart:async';

import 'package:work_helper/core/core.dart';
import 'package:work_helper/features/features.dart';

final class InMemoryTasksRepo implements TasksRepo {
  InMemoryTasksRepo(this._logger) {
    _emit();
  }

  final AppLogger _logger;
  final StreamController<List<Task>> _c = StreamController.broadcast();
  final List<Task> _items = [];
  int _id = 1;

  @override
  Stream<List<Task>> watchAll() => _c.stream;

  @override
  Future<int> add({required String title, required TaskPriority priority}) async {
    final now = DateTime.now();
    final id = _id++;
    _items.insert(
      0,
      Task(id: id, title: title, isDone: false, createdAt: now, priority: priority),
    );
    _logger.info('tasks.add(in_memory)', data: {'id': id});
    _emit();
    return id;
  }

  @override
  Future<void> delete({required int id}) async {
    _items.removeWhere((t) => t.id == id);
    _emit();
  }

  @override
  Future<void> setDone({required int id, required bool isDone}) async {
    final idx = _items.indexWhere((t) => t.id == id);
    if (idx < 0) return;
    final t = _items[idx];
    _items[idx] = Task(id: t.id, title: t.title, isDone: isDone, createdAt: t.createdAt, priority: t.priority);
    _emit();
  }

  void _emit() => _c.add(List.unmodifiable(_items));
}

final class InMemoryNotesRepo implements NotesRepo {
  InMemoryNotesRepo(this._logger) {
    _emit();
  }

  final AppLogger _logger;
  final StreamController<List<Note>> _c = StreamController.broadcast();
  final List<Note> _items = [];
  int _id = 1;

  @override
  Stream<List<Note>> watchAll() => _c.stream;

  @override
  Future<int> addChecklist({required String title, required List<String> items}) async {
    final id = _id++;
    final now = DateTime.now();
    _items.insert(
      0,
      Note(
        id: id,
        title: title,
        body: '',
        createdAt: now,
        isPinned: false,
        checklist: items.map((t) => NoteChecklistItem(text: t, isDone: false)).toList(growable: false),
      ),
    );
    _logger.info('notes.addChecklist(in_memory)', data: {'id': id});
    _emit();
    return id;
  }

  @override
  Future<int> addText({required String title, required String body}) async {
    final id = _id++;
    final now = DateTime.now();
    _items.insert(
      0,
      Note(id: id, title: title, body: body, createdAt: now, isPinned: false, checklist: const []),
    );
    _logger.info('notes.addText(in_memory)', data: {'id': id});
    _emit();
    return id;
  }

  @override
  Future<void> delete({required int id}) async {
    _items.removeWhere((n) => n.id == id);
    _emit();
  }

  @override
  Future<void> setPinned({required int id, required bool isPinned}) async {
    final idx = _items.indexWhere((n) => n.id == id);
    if (idx < 0) return;
    final n = _items[idx];
    _items[idx] = Note(
      id: n.id,
      title: n.title,
      body: n.body,
      createdAt: n.createdAt,
      isPinned: isPinned,
      checklist: n.checklist,
    );
    _emit();
  }

  @override
  Future<void> toggleChecklistItem({required int id, required int index}) async {
    final idx = _items.indexWhere((n) => n.id == id);
    if (idx < 0) return;
    final n = _items[idx];
    if (index < 0 || index >= n.checklist.length) return;
    final list = n.checklist.toList(growable: true);
    final it = list[index];
    list[index] = NoteChecklistItem(text: it.text, isDone: !it.isDone);
    _items[idx] = Note(
      id: n.id,
      title: n.title,
      body: n.body,
      createdAt: n.createdAt,
      isPinned: n.isPinned,
      checklist: List.unmodifiable(list),
    );
    _emit();
  }

  void _emit() {
    final list = [..._items];
    list.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.createdAt.compareTo(a.createdAt);
    });
    _c.add(List.unmodifiable(list));
  }
}

