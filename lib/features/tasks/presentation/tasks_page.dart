import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import 'package:work_helper/core/core.dart';
import 'package:work_helper/features/tasks/tasks.dart';

@RoutePage()
final class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

final class _TasksPageState extends State<TasksPage> {
  late final TasksVm vm = sl<TasksVm>();
  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Задачи')),
      body: AdaptivePadding(
        child: _TasksBody(vm: vm, searchController: searchController),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTask(context, vm),
        icon: const Icon(Icons.add),
        label: const Text('Добавить'),
      ),
    );
  }
}

final class _TasksBody extends StatefulWidget {
  const _TasksBody({required this.vm, required this.searchController});

  final TasksVm vm;
  final TextEditingController searchController;

  @override
  State<_TasksBody> createState() => _TasksBodyState();
}

final class _TasksBodyState extends State<_TasksBody> {
  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ValueListenableBuilder<TasksScope>(
          valueListenable: vm.scope,
          builder: (context, scope, _) {
            return SegmentedButton<TasksScope>(
              segments: const [
                ButtonSegment(value: TasksScope.today, label: Text('Сегодня')),
                ButtonSegment(value: TasksScope.all, label: Text('Все')),
              ],
              selected: {scope},
              onSelectionChanged: (s) => vm.setScope(s.first),
            );
          },
        ),
        const SizedBox(height: 12),
        SearchField(
          controller: widget.searchController,
          hintText: 'Поиск по задачам',
          onChanged: vm.setQuery,
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ValueListenableBuilder<List<Task>>(
            valueListenable: vm.visible,
            builder: (context, tasks, _) {
              if (tasks.isEmpty) {
                return const Center(child: Text('Пусто. Добавь первую задачу.'));
              }
              return ListView.separated(
                itemCount: tasks.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final t = tasks[i];
                  final color = t.priority == TaskPriority.high
                      ? Theme.of(context).colorScheme.error
                      : Theme.of(context).colorScheme.primary;
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      leading: Checkbox(
                        value: t.isDone,
                        onChanged: (_) => vm.toggleDone(t),
                      ),
                      title: Text(
                        t.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.isDone
                            ? const TextStyle(decoration: TextDecoration.lineThrough)
                            : null,
                      ),
                      subtitle: Text('${DateTimeUtils.yMd(t.createdAt)} • ${t.priority == TaskPriority.high ? 'Высокий' : 'Обычный'}'),
                      trailing: Icon(Icons.flag_outlined, color: color),
                      onLongPress: () => _confirmDeleteTask(context, vm, t),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

Future<void> _confirmDeleteTask(BuildContext context, TasksVm vm, Task t) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Удалить задачу?'),
        content: Text(t.title),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Удалить')),
        ],
      );
    },
  );
  if (ok == true) {
    await vm.delete(t);
  }
}

Future<void> _showAddTask(BuildContext context, TasksVm vm) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _AddTaskSheet(vm: vm),
  );
}

final class _AddTaskSheet extends StatefulWidget {
  const _AddTaskSheet({required this.vm});

  final TasksVm vm;

  @override
  State<_AddTaskSheet> createState() => _AddTaskSheetState();
}

final class _AddTaskSheetState extends State<_AddTaskSheet> {
  final TextEditingController titleCtrl = TextEditingController();
  final ValueNotifier<TaskPriority> priority = ValueNotifier(TaskPriority.normal);

  @override
  void dispose() {
    titleCtrl.dispose();
    priority.dispose();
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
          const Text('Новая задача', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          TextField(
            controller: titleCtrl,
            autofocus: true,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(hintText: 'Например: созвон с клиентом'),
          ),
          const SizedBox(height: 12),
          ValueListenableBuilder<TaskPriority>(
            valueListenable: priority,
            builder: (context, p, _) {
              return SegmentedButton<TaskPriority>(
                segments: const [
                  ButtonSegment(value: TaskPriority.high, label: Text('Высокий')),
                  ButtonSegment(value: TaskPriority.normal, label: Text('Обычный')),
                ],
                selected: {p},
                onSelectionChanged: (s) => priority.value = s.first,
              );
            },
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () async {
              await widget.vm.addTask(title: titleCtrl.text, priority: priority.value);
              if (context.mounted) Navigator.of(context).pop();
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }
}

