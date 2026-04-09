import 'dart:async';

import 'package:objectbox/objectbox.dart';

import 'package:work_helper/core/core.dart';
import 'package:work_helper/features/links/links.dart';

final class ObjectBoxLinksRepo implements LinksRepo {
  ObjectBoxLinksRepo(ObjectBoxStore store, this._logger)
      : _box = store.store.box<LinkDto>() {
    _controller = StreamController<List<Link>>.broadcast(onListen: _emitLatest);
    _seedDefaultsIfEmpty();
    _emitLatest();
  }

  final AppLogger _logger;
  final Box<LinkDto> _box;
  late final StreamController<List<Link>> _controller;

  @override
  Stream<List<Link>> watchAll() => _controller.stream;

  @override
  Future<int> add({required String title, required String url, required LinkIconKind icon}) async {
    final dto = LinkDto(
      title: title.trim(),
      url: url.trim(),
      iconIndex: icon.index,
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    final id = _box.put(dto);
    _logger.info('links.add', data: {'id': id, 'icon': icon.name});
    _emitLatest();
    return id;
  }

  @override
  Future<void> delete({required int id}) async {
    _box.remove(id);
    _logger.warn('links.delete', data: {'id': id});
    _emitLatest();
  }

  void _emitLatest() {
    final list = _box.getAll();
    list.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    _controller.add(list.map(LinkMapper.toDomain).toList(growable: false));
  }

  void _seedDefaultsIfEmpty() {
    if (_box.count() > 0) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final items = <LinkDto>[
      LinkDto(title: 'Google Docs', url: 'https://docs.google.com', iconIndex: LinkIconKind.docs.index, createdAtMs: now),
      LinkDto(title: 'Notion', url: 'https://www.notion.so', iconIndex: LinkIconKind.notion.index, createdAtMs: now),
      LinkDto(title: 'Figma', url: 'https://www.figma.com', iconIndex: LinkIconKind.figma.index, createdAtMs: now),
      LinkDto(title: 'Zoom', url: 'https://zoom.us', iconIndex: LinkIconKind.zoom.index, createdAtMs: now),
      LinkDto(title: 'Gmail', url: 'https://mail.google.com', iconIndex: LinkIconKind.gmail.index, createdAtMs: now),
      LinkDto(title: 'Trello', url: 'https://trello.com', iconIndex: LinkIconKind.trello.index, createdAtMs: now),
      LinkDto(title: 'Яндекс.Диск', url: 'https://disk.yandex.ru', iconIndex: LinkIconKind.yandexDisk.index, createdAtMs: now),
      LinkDto(title: 'GitHub', url: 'https://github.com', iconIndex: LinkIconKind.github.index, createdAtMs: now),
      LinkDto(title: 'Slack', url: 'https://slack.com', iconIndex: LinkIconKind.slack.index, createdAtMs: now),
    ];
    _box.putMany(items);
    _logger.info('links.seedDefaults', data: {'count': items.length});
  }
}

