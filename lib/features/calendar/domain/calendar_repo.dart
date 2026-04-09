import 'package:work_helper/features/calendar/calendar.dart';

abstract interface class CalendarRepo {
  Stream<List<CalendarEvent>> watchAll();

  Future<int> add({
    required String title,
    required DateTime start,
    required int durationMinutes,
    required bool isWork,
  });

  Future<void> delete({required int id});
}

