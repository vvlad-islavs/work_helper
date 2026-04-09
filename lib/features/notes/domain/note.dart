final class NoteChecklistItem {
  const NoteChecklistItem({required this.text, required this.isDone});

  final String text;
  final bool isDone;
}

final class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isPinned,
    required this.checklist,
  });

  final int id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isPinned;
  final List<NoteChecklistItem> checklist;

  bool get hasChecklist => checklist.isNotEmpty;
}

