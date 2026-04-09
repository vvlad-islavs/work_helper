enum LinkIconKind { docs, notion, figma, zoom, gmail, trello, yandexDisk, github, slack, web }

final class Link {
  const Link({
    required this.id,
    required this.title,
    required this.url,
    required this.icon,
    required this.createdAt,
  });

  final int id;
  final String title;
  final String url;
  final LinkIconKind icon;
  final DateTime createdAt;
}

