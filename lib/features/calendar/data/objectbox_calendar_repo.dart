import 'dart:async';

import 'package:objectbox/objectbox.dart';

import 'package:work_helper/core/core.dart';
import 'package:work_helper/features/calendar/calendar.dart';

final class ObjectBoxCalendarRepo implements CalendarRepo {
  ObjectBoxCalendarRepo(ObjectBoxStore store, this._logger) : _box = store.store.box<EventDto>() {
    _controller = StreamController<List<CalendarEvent>>.broadcast(onListen: _emitLatest);
    _emitLatest();
  }

  final AppLogger _logger;
  final Box<EventDto> _box;
  late final StreamController<List<CalendarEvent>> _controller;

  @override
  Stream<List<CalendarEvent>> watchAll() => _controller.stream;

  @override
  Future<int> add({
    required String title,
    required DateTime start,
    required int durationMinutes,
    required bool isWork,
  }) async {
    final dto = EventDto(
      title: title.trim(),
      startMs: start.millisecondsSinceEpoch,
      durationMinutes: durationMinutes.clamp(5, 24 * 60),
      isWork: isWork,
    );
    final id = _box.put(dto);
    _logger.info('calendar.add', data: {'id': id, 'isWork': isWork});
    _emitLatest();
    return id;
  }

  @override
  Future<void> delete({required int id}) async {
    _box.remove(id);
    _logger.warn('calendar.delete', data: {'id': id});
    _emitLatest();
  }

  void _emitLatest() {
    final list = _box.getAll();
    list.sort((a, b) => a.startMs.compareTo(b.startMs));
    _controller.add(list.map(EventMapper.toDomain).toList(growable: false));
  }
}

