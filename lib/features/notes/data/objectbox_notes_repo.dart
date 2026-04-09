import 'dart:async';
import 'dart:convert';

import 'package:objectbox/objectbox.dart';

import 'package:work_helper/core/core.dart';
import 'package:work_helper/features/notes/notes.dart';

final class ObjectBoxNotesRepo implements NotesRepo {
  ObjectBoxNotesRepo(ObjectBoxStore store, this._logger) : _box = store.store.box<NoteDto>() {
    _controller = StreamController<List<Note>>.broadcast(onListen: _emitLatest);
    _emitLatest();
  }

  final AppLogger _logger;
  final Box<NoteDto> _box;
  late final StreamController<List<Note>> _controller;

  @override
  Stream<List<Note>> watchAll() => _controller.stream;

  @override
  Future<int> addText({required String title, required String body}) async {
    final dto = NoteDto(
      title: title.trim(),
      body: body.trim(),
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
      checklistJson: '',
    );
    final id = _box.put(dto);
    _logger.info('notes.addText', data: {'id': id});
    _emitLatest();
    return id;
  }

  @override
  Future<int> addChecklist({required String title, required List<String> items}) async {
    final clean = items.map((e) => e.trim()).where((e) => e.isNotEmpty).toList(growable: false);
    final jsonStr = json.encode(clean.map((t) => {'text': t, 'isDone': false}).toList(growable: false));
    final dto = NoteDto(
      title: title.trim(),
      body: '',
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
      checklistJson: jsonStr,
    );
    final id = _box.put(dto);
    _logger.info('notes.addChecklist', data: {'id': id, 'items': clean.length});
    _emitLatest();
    return id;
  }

  @override
  Future<void> setPinned({required int id, required bool isPinned}) async {
    final dto = _box.get(id);
    if (dto == null) return;
    dto.isPinned = isPinned;
    _box.put(dto);
    _logger.info('notes.setPinned', data: {'id': id, 'isPinned': isPinned});
    _emitLatest();
  }

  @override
  Future<void> toggleChecklistItem({required int id, required int index}) async {
    final dto = _box.get(id);
    if (dto == null) return;
    final checklist = NoteMapper.toDomain(dto).checklist.toList(growable: true);
    if (index < 0 || index >= checklist.length) return;
    final it = checklist[index];
    checklist[index] = NoteChecklistItem(text: it.text, isDone: !it.isDone);
    dto.checklistJson = json.encode(
      checklist.map((e) => {'text': e.text, 'isDone': e.isDone}).toList(growable: false),
    );
    _box.put(dto);
    _logger.info('notes.toggleChecklistItem', data: {'id': id, 'index': index});
    _emitLatest();
  }

  @override
  Future<void> delete({required int id}) async {
    _box.remove(id);
    _logger.warn('notes.delete', data: {'id': id});
    _emitLatest();
  }

  void _emitLatest() {
    final list = _box.getAll();
    list.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.createdAtMs.compareTo(a.createdAtMs);
    });
    _controller.add(list.map(NoteMapper.toDomain).toList(growable: false));
  }
}

