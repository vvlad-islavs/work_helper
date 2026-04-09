import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import 'package:work_helper/core/core.dart';
import 'package:work_helper/features/calendar/calendar.dart';

@RoutePage()
final class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

final class _CalendarPageState extends State<CalendarPage> {
  late final CalendarVm vm = sl<CalendarVm>();

  @override
  void dispose() {
    vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Календарь')),
      body: AdaptivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: ValueListenableBuilder<CalendarView>(
                    valueListenable: vm.view,
                    builder: (context, v, _) {
                      return SegmentedButton<CalendarView>(
                        segments: const [
                          ButtonSegment(value: CalendarView.week, label: Text('Неделя')),
                          ButtonSegment(value: CalendarView.month, label: Text('Месяц')),
                        ],
                        selected: {v},
                        onSelectionChanged: (s) => vm.setView(s.first),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                ValueListenableBuilder<bool>(
                  valueListenable: vm.workOnly,
                  builder: (context, v, _) {
                    return FilterChip(
                      label: const Text('Только рабочие'),
                      selected: v,
                      onSelected: vm.setWorkOnly,
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            ValueListenableBuilder<DateTime>(
              valueListenable: vm.anchor,
              builder: (context, a, _) {
                return OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                      initialDate: a,
                    );
                    if (picked != null) vm.setAnchor(picked);
                  },
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text('Якорь: ${DateTimeUtils.yMd(a)}'),
                );
              },
            ),
            const SizedBox(height: 12),
            const SectionHeader(title: 'События'),
            Expanded(
              child: ValueListenableBuilder<List<CalendarEvent>>(
                valueListenable: vm.visible,
                builder: (context, events, _) {
                  if (events.isEmpty) return const Center(child: Text('Нет событий в выбранном периоде.'));
                  return ListView.separated(
                    itemCount: events.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final e = events[i];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          leading: Icon(e.isWork ? Icons.work_outline : Icons.event_outlined),
                          title: Text(e.title),
                          subtitle: Text('${DateTimeUtils.yMd(e.start)} • ${DateTimeUtils.hm(e.start)}–${DateTimeUtils.hm(e.end)} • ${e.durationMinutes} мин'),
                          onLongPress: () => _confirmDeleteEvent(context, vm, e),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEvent(context, vm),
        icon: const Icon(Icons.add),
        label: const Text('Добавить'),
      ),
    );
  }
}

Future<void> _confirmDeleteEvent(BuildContext context, CalendarVm vm, CalendarEvent e) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Удалить событие?'),
        content: Text(e.title),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Удалить')),
        ],
      );
    },
  );
  if (ok == true) {
    await vm.delete(e);
  }
}

Future<void> _showAddEvent(BuildContext context, CalendarVm vm) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _AddEventSheet(vm: vm),
  );
}

final class _AddEventSheet extends StatefulWidget {
  const _AddEventSheet({required this.vm});

  final CalendarVm vm;

  @override
  State<_AddEventSheet> createState() => _AddEventSheetState();
}

final class _AddEventSheetState extends State<_AddEventSheet> {
  final TextEditingController titleCtrl = TextEditingController();
  final ValueNotifier<DateTime> date = ValueNotifier(DateTimeUtils.dateOnly(DateTime.now()));
  final ValueNotifier<TimeOfDay> time = ValueNotifier(const TimeOfDay(hour: 10, minute: 0));
  final ValueNotifier<int> duration = ValueNotifier(30);
  final ValueNotifier<bool> isWork = ValueNotifier(true);

  @override
  void dispose() {
    titleCtrl.dispose();
    date.dispose();
    time.dispose();
    duration.dispose();
    isWork.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.only(left: 16, right: 16, top: 8, bottom: bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Новое событие', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: 'Название')),
          const SizedBox(height: 12),
          ValueListenableBuilder<DateTime>(
            valueListenable: date,
            builder: (context, d, _) {
              return OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    initialDate: d,
                  );
                  if (picked != null) date.value = picked;
                },
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(DateTimeUtils.yMd(d)),
              );
            },
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<TimeOfDay>(
            valueListenable: time,
            builder: (context, t, _) {
              return OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showTimePicker(context: context, initialTime: t);
                  if (picked != null) time.value = picked;
                },
                icon: const Icon(Icons.schedule_outlined),
                label: Text(t.format(context)),
              );
            },
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<int>(
            valueListenable: duration,
            builder: (context, v, _) {
              return DropdownButtonFormField<int>(
                initialValue: v,
                items: const [15, 30, 45, 60, 90, 120]
                    .map((m) => DropdownMenuItem(value: m, child: Text('$m мин')))
                    .toList(growable: false),
                onChanged: (x) => duration.value = x ?? v,
                decoration: const InputDecoration(labelText: 'Длительность'),
              );
            },
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<bool>(
            valueListenable: isWork,
            builder: (context, v, _) {
              return SwitchListTile(
                value: v,
                onChanged: (x) => isWork.value = x,
                title: const Text('Рабочее событие'),
                contentPadding: EdgeInsets.zero,
              );
            },
          ),
          FilledButton(
            onPressed: () async {
              final title = titleCtrl.text.trim();
              if (title.isEmpty) return;
              final d = date.value;
              final t = time.value;
              final start = DateTime(d.year, d.month, d.day, t.hour, t.minute);
              await widget.vm.add(
                title: title,
                start: start,
                durationMinutes: duration.value,
                isWork: isWork.value,
              );
              if (context.mounted) Navigator.of(context).pop();
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }
}

