import 'package:work_helper/features/calendar/calendar.dart';

final class EventMapper {
  static CalendarEvent toDomain(EventDto dto) {
    return CalendarEvent(
      id: dto.id,
      title: dto.title,
      start: DateTime.fromMillisecondsSinceEpoch(dto.startMs),
      durationMinutes: dto.durationMinutes,
      isWork: dto.isWork,
    );
  }
}

