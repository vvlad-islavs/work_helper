import 'package:work_helper/features/links/links.dart';

final class LinkMapper {
  static Link toDomain(LinkDto dto) {
    final idx = dto.iconIndex.clamp(0, LinkIconKind.values.length - 1);
    return Link(
      id: dto.id,
      title: dto.title,
      url: dto.url,
      icon: LinkIconKind.values[idx],
      createdAt: DateTime.fromMillisecondsSinceEpoch(dto.createdAtMs),
    );
  }
}

