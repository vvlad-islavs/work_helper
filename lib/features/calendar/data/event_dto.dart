import 'package:objectbox/objectbox.dart';

@Entity()
final class EventDto {
  EventDto({
    this.id = 0,
    required this.title,
    required this.startMs,
    required this.durationMinutes,
    this.isWork = true,
  });

  @Id()
  int id;

  String title;
  int startMs;
  int durationMinutes;
  bool isWork;
}

