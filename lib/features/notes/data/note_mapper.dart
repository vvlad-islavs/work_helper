import 'dart:convert';

import 'package:work_helper/features/notes/notes.dart';

final class NoteMapper {
  static Note toDomain(NoteDto dto) {
    return Note(
      id: dto.id,
      title: dto.title,
      body: dto.body,
      createdAt: DateTime.fromMillisecondsSinceEpoch(dto.createdAtMs),
      isPinned: dto.isPinned,
      checklist: _decodeChecklist(dto.checklistJson),
    );
  }

  static NoteDto toDto(Note note) {
    return NoteDto(
      id: note.id,
      title: note.title,
      body: note.body,
      createdAtMs: note.createdAt.millisecondsSinceEpoch,
      isPinned: note.isPinned,
      checklistJson: _encodeChecklist(note.checklist),
    );
  }

  static List<NoteChecklistItem> _decodeChecklist(String jsonStr) {
    if (jsonStr.trim().isEmpty) return const [];
    try {
      final raw = json.decode(jsonStr);
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((m) => NoteChecklistItem(
                text: (m['text'] ?? '').toString(),
                isDone: (m['isDone'] == true),
              ))
          .where((it) => it.text.trim().isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  static String _encodeChecklist(List<NoteChecklistItem> items) {
    if (items.isEmpty) return '';
    final list = items.map((it) => {'text': it.text, 'isDone': it.isDone}).toList(growable: false);
    return json.encode(list);
  }
}

