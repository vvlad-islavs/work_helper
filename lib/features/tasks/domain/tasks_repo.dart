import 'package:work_helper/features/tasks/tasks.dart';

abstract interface class TasksRepo {
  Stream<List<Task>> watchAll();

  Future<int> add({required String title, required TaskPriority priority});
  Future<void> setDone({required int id, required bool isDone});
  Future<void> delete({required int id});
}

