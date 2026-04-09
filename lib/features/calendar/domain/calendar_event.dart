final class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.durationMinutes,
    required this.isWork,
  });

  final int id;
  final String title;
  final DateTime start;
  final int durationMinutes;
  final bool isWork;

  DateTime get end => start.add(Duration(minutes: durationMinutes));
}

