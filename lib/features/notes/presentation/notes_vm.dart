import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:work_helper/core/core.dart';
import 'package:work_helper/features/notes/notes.dart';

final class NotesVm extends ChangeNotifier {
  NotesVm(this._repo, this._logger) {
    _sub = _repo.watchAll().listen(_onAll);
  }

  final NotesRepo _repo;
  final AppLogger _logger;

  final ValueNotifier<String> query = ValueNotifier('');
  final ValueNotifier<List<Note>> visible = ValueNotifier(const []);

  List<Note> _all = const [];
  StreamSubscription<List<Note>>? _sub;

  void _onAll(List<Note> notes) {
    _all = notes;
    _recompute();
  }

  void setQuery(String v) {
    final q = v.trim();
    if (query.value == q) return;
    query.value = q;
    _recompute();
  }

  Future<void> addText({required String title, required String body}) async {
    if (title.trim().isEmpty && body.trim().isEmpty) return;
    await _repo.addText(title: title.trim().isEmpty ? 'Без названия' : title, body: body);
  }

  Future<void> addChecklist({required String title, required List<String> items}) async {
    final clean = items.map((e) => e.trim()).where((e) => e.isNotEmpty).toList(growable: false);
    if (clean.isEmpty) return;
    await _repo.addChecklist(title: title.trim().isEmpty ? 'Чек-лист' : title, items: clean);
  }

  Future<void> togglePin(Note note) => _repo.setPinned(id: note.id, isPinned: !note.isPinned);
  Future<void> toggleChecklist(Note note, int index) => _repo.toggleChecklistItem(id: note.id, index: index);
  Future<void> delete(Note note) => _repo.delete(id: note.id);

  void _recompute() {
    final q = query.value.toLowerCase();
    Iterable<Note> notes = _all;
    if (q.isNotEmpty) {
      notes = notes.where((n) {
        final t = n.title.toLowerCase();
        final b = n.body.toLowerCase();
        return t.contains(q) || b.contains(q);
      });
    }
    final list = notes.toList(growable: false);
    visible.value = list;
    _logger.info('notes.visible', data: {'count': list.length});
  }

  @override
  void dispose() {
    _sub?.cancel();
    query.dispose();
    visible.dispose();
    super.dispose();
  }
}

