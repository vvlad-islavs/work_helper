import 'dart:async';

import 'package:objectbox/objectbox.dart';

import 'package:work_helper/core/core.dart';
import 'package:work_helper/features/tasks/tasks.dart';

final class ObjectBoxTasksRepo implements TasksRepo {
  ObjectBoxTasksRepo(ObjectBoxStore store, this._logger) : _box = store.store.box<TaskDto>() {
    _controller = StreamController<List<Task>>.broadcast(onListen: _emitLatest);
    _emitLatest();
  }

  final AppLogger _logger;
  final Box<TaskDto> _box;
  late final StreamController<List<Task>> _controller;

  @override
  Stream<List<Task>> watchAll() {
    return _controller.stream;
  }

  @override
  Future<int> add({required String title, required TaskPriority priority}) async {
    final dto = TaskDto(
      title: title.trim(),
      isDone: false,
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
      priorityIndex: priority.index,
    );
    final id = _box.put(dto);
    _logger.info('tasks.add', data: {'id': id, 'priority': priority.name});
    _emitLatest();
    return id;
  }

  @override
  Future<void> setDone({required int id, required bool isDone}) async {
    final dto = _box.get(id);
    if (dto == null) return;
    dto.isDone = isDone;
    _box.put(dto);
    _logger.info('tasks.setDone', data: {'id': id, 'isDone': isDone});
    _emitLatest();
  }

  @override
  Future<void> delete({required int id}) async {
    _box.remove(id);
    _logger.warn('tasks.delete', data: {'id': id});
    _emitLatest();
  }

  void _emitLatest() {
    final list = _box.getAll();
    list.sort((a, b) => b.createdAtMs.compareTo(a.createdAtMs));
    _controller.add(list.map(TaskMapper.toDomain).toList(growable: false));
  }
}

