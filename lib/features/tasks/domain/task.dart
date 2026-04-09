enum TaskPriority { high, normal }

final class Task {
  const Task({
    required this.id,
    required this.title,
    required this.isDone,
    required this.createdAt,
    required this.priority,
  });

  final int id;
  final String title;
  final bool isDone;
  final DateTime createdAt;
  final TaskPriority priority;
}

