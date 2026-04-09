import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:work_helper/core/core.dart';
import 'package:work_helper/features/tasks/tasks.dart';

enum TasksScope { today, all }

final class TasksVm extends ChangeNotifier {
  TasksVm(this._repo, this._logger) {
    _sub = _repo.watchAll().listen(_onAllTasks);
  }

  final TasksRepo _repo;
  final AppLogger _logger;

  final ValueNotifier<TasksScope> scope = ValueNotifier(TasksScope.today);
  final ValueNotifier<String> query = ValueNotifier('');
  final ValueNotifier<List<Task>> visible = ValueNotifier(const []);

  List<Task> _all = const [];
  StreamSubscription<List<Task>>? _sub;

  void _onAllTasks(List<Task> tasks) {
    _all = tasks;
    _recompute();
  }

  void setScope(TasksScope v) {
    if (scope.value == v) return;
    scope.value = v;
    _recompute();
  }

  void setQuery(String v) {
    final q = v.trim();
    if (query.value == q) return;
    query.value = q;
    _recompute();
  }

  Future<void> addTask({required String title, required TaskPriority priority}) async {
    final t = title.trim();
    if (t.isEmpty) return;
    await _repo.add(title: t, priority: priority);
  }

  Future<void> toggleDone(Task task) async {
    await _repo.setDone(id: task.id, isDone: !task.isDone);
  }

  Future<void> delete(Task task) async {
    await _repo.delete(id: task.id);
  }

  void _recompute() {
    final now = DateTime.now();
    final q = query.value.toLowerCase();

    Iterable<Task> tasks = _all;
    if (scope.value == TasksScope.today) {
      tasks = tasks.where((t) => DateTimeUtils.isSameDay(t.createdAt, now));
    }
    if (q.isNotEmpty) {
      tasks = tasks.where((t) => t.title.toLowerCase().contains(q));
    }

    final list = tasks.toList(growable: false);
    visible.value = list;
    _logger.info('tasks.visible', data: {'count': list.length, 'scope': scope.value.name});
  }

  @override
  void dispose() {
    _sub?.cancel();
    scope.dispose();
    query.dispose();
    visible.dispose();
    super.dispose();
  }
}

