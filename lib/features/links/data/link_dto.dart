import 'package:objectbox/objectbox.dart';

@Entity()
final class LinkDto {
  LinkDto({
    this.id = 0,
    required this.title,
    required this.url,
    required this.iconIndex,
    required this.createdAtMs,
  });

  @Id()
  int id;

  String title;
  String url;
  int iconIndex;
  int createdAtMs;
}

