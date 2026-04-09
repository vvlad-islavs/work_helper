import 'package:work_helper/features/notes/notes.dart';

abstract interface class NotesRepo {
  Stream<List<Note>> watchAll();

  Future<int> addText({required String title, required String body});
  Future<int> addChecklist({required String title, required List<String> items});

  Future<void> setPinned({required int id, required bool isPinned});
  Future<void> toggleChecklistItem({required int id, required int index});
  Future<void> delete({required int id});
}

