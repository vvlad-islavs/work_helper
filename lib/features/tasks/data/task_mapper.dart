import 'package:work_helper/features/tasks/tasks.dart';

final class TaskMapper {
  static Task toDomain(TaskDto dto) {
    return Task(
      id: dto.id,
      title: dto.title,
      isDone: dto.isDone,
      createdAt: DateTime.fromMillisecondsSinceEpoch(dto.createdAtMs),
      priority: _priorityFromIndex(dto.priorityIndex),
    );
  }

  static TaskDto toDto(Task task) {
    return TaskDto(
      id: task.id,
      title: task.title,
      isDone: task.isDone,
      createdAtMs: task.createdAt.millisecondsSinceEpoch,
      priorityIndex: task.priority.index,
    );
  }

  static TaskPriority _priorityFromIndex(int v) {
    final idx = v.clamp(0, TaskPriority.values.length - 1);
    return TaskPriority.values[idx];
  }
}

