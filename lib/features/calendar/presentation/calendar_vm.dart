import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:work_helper/core/core.dart';
import 'package:work_helper/features/calendar/calendar.dart';

enum CalendarView { week, month }

final class CalendarVm extends ChangeNotifier {
  CalendarVm(this._repo, this._logger) {
    _sub = _repo.watchAll().listen(_onAll);
  }

  final CalendarRepo _repo;
  final AppLogger _logger;

  final ValueNotifier<CalendarView> view = ValueNotifier(CalendarView.week);
  final ValueNotifier<bool> workOnly = ValueNotifier(false);
  final ValueNotifier<DateTime> anchor = ValueNotifier(DateTimeUtils.dateOnly(DateTime.now()));
  final ValueNotifier<List<CalendarEvent>> visible = ValueNotifier(const []);

  List<CalendarEvent> _all = const [];
  StreamSubscription<List<CalendarEvent>>? _sub;

  void _onAll(List<CalendarEvent> list) {
    _all = list;
    _recompute();
  }

  void setView(CalendarView v) {
    if (view.value == v) return;
    view.value = v;
    _recompute();
  }

  void setWorkOnly(bool v) {
    if (workOnly.value == v) return;
    workOnly.value = v;
    _recompute();
  }

  void setAnchor(DateTime d) {
    final next = DateTimeUtils.dateOnly(d);
    if (DateTimeUtils.isSameDay(anchor.value, next)) return;
    anchor.value = next;
    _recompute();
  }

  Future<void> add({
    required String title,
    required DateTime start,
    required int durationMinutes,
    required bool isWork,
  }) =>
      _repo.add(title: title, start: start, durationMinutes: durationMinutes, isWork: isWork);

  Future<void> delete(CalendarEvent e) => _repo.delete(id: e.id);

  void _recompute() {
    final a = anchor.value;
    final start = view.value == CalendarView.week ? a.subtract(Duration(days: a.weekday - 1)) : DateTime(a.year, a.month, 1);
    final end = view.value == CalendarView.week ? start.add(const Duration(days: 7)) : DateTime(a.year, a.month + 1, 1);

    Iterable<CalendarEvent> list = _all.where((e) => !e.start.isBefore(start) && e.start.isBefore(end));
    if (workOnly.value) list = list.where((e) => e.isWork);
    final out = list.toList(growable: false);
    visible.value = out;
    _logger.info('calendar.visible', data: {'count': out.length, 'view': view.value.name, 'workOnly': workOnly.value});
  }

  @override
  void dispose() {
    _sub?.cancel();
    view.dispose();
    workOnly.dispose();
    anchor.dispose();
    visible.dispose();
    super.dispose();
  }
}

