import 'package:objectbox/objectbox.dart';

@Entity()
final class NoteDto {
  NoteDto({
    this.id = 0,
    required this.title,
    required this.body,
    required this.createdAtMs,
    this.isPinned = false,
    this.checklistJson = '',
  });

  @Id()
  int id;

  String title;
  String body;
  int createdAtMs;
  bool isPinned;

  /// JSON list of checklist items: [{text, isDone}, ...]
  String checklistJson;
}

