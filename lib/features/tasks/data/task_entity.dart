import 'package:objectbox/objectbox.dart';

@Entity()
final class TaskDto {
  TaskDto({
    this.id = 0,
    required this.title,
    required this.createdAtMs,
    this.isDone = false,
    this.priorityIndex = 1,
  });

  @Id()
  int id;

  String title;
  bool isDone;
  int createdAtMs;

  /// 0 = high, 1 = normal
  int priorityIndex;
}
