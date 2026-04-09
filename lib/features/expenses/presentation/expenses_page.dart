import 'package:auto_route/auto_route.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:work_helper/core/core.dart';
import 'package:work_helper/features/expenses/expenses.dart';

@RoutePage()
final class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

final class _ExpensesPageState extends State<ExpensesPage> {
  late final ExpensesVm vm = sl<ExpensesVm>();

  @override
  void dispose() {
    vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Расходы')),
      body: AdaptivePadding(
        child: ValueListenableBuilder<List<Expense>>(
          valueListenable: vm.all,
          builder: (context, all, _) {
            final total = vm.monthTotalCents(now) / 100.0;
            final byCat = vm.monthByCategoryCents(now);
            final sections = byCat.entries.map((e) {
              final color = _categoryColor(context, e.key);
              return PieChartSectionData(
                value: e.value.toDouble(),
                title: '',
                radius: 36,
                color: color,
              );
            }).toList(growable: false);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: 'Текущий месяц',
                  trailing: Text(total.toStringAsFixed(2)),
                ),
                if (byCat.isNotEmpty)
                  SizedBox(
                    height: 140,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(child: PieChart(PieChartData(sections: sections))),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ListView(
                                children: [
                                  for (final e in byCat.entries)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 10,
                                            height: 10,
                                            decoration: BoxDecoration(
                                              color: _categoryColor(context, e.key),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(child: Text(e.key.label)),
                                          Text((e.value / 100.0).toStringAsFixed(2)),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                SectionHeader(title: 'Все расходы'),
                Expanded(
                  child: all.isEmpty
                      ? const Center(child: Text('Пока нет расходов.'))
                      : ListView.separated(
                          itemCount: all.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 8),
                          itemBuilder: (context, i) {
                            final e = all[i];
                            return Card(
                              clipBehavior: Clip.antiAlias,
                              child: ListTile(
                                title: Text('${e.category.label} • ${(e.amountCents / 100.0).toStringAsFixed(2)}'),
                                subtitle: Text('${DateTimeUtils.yMd(e.date)}${e.comment.isEmpty ? '' : ' • ${e.comment}'}'),
                                onLongPress: () => _confirmDeleteExpense(context, vm, e),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddExpense(context, vm),
        icon: const Icon(Icons.add),
        label: const Text('Добавить'),
      ),
    );
  }
}

Color _categoryColor(BuildContext context, ExpenseCategory c) {
  final scheme = Theme.of(context).colorScheme;
  return switch (c) {
    ExpenseCategory.transport => const Color(0xFF0EA5E9), // sky
    ExpenseCategory.food => const Color(0xFFF59E0B), // amber
    ExpenseCategory.software => scheme.primary, // indigo
    ExpenseCategory.stationery => const Color(0xFF22C55E), // green
    ExpenseCategory.other => scheme.outlineVariant,
  };
}

Future<void> _confirmDeleteExpense(BuildContext context, ExpensesVm vm, Expense e) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Удалить расход?'),
        content: Text('${e.category.label} • ${(e.amountCents / 100.0).toStringAsFixed(2)}'),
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

Future<void> _showAddExpense(BuildContext context, ExpensesVm vm) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _AddExpenseSheet(vm: vm),
  );
}

final class _AddExpenseSheet extends StatefulWidget {
  const _AddExpenseSheet({required this.vm});

  final ExpensesVm vm;

  @override
  State<_AddExpenseSheet> createState() => _AddExpenseSheetState();
}

final class _AddExpenseSheetState extends State<_AddExpenseSheet> {
  final TextEditingController amountCtrl = TextEditingController();
  final TextEditingController commentCtrl = TextEditingController();
  final ValueNotifier<ExpenseCategory> category = ValueNotifier(ExpenseCategory.food);
  final ValueNotifier<DateTime> date = ValueNotifier(DateTime.now());

  @override
  void dispose() {
    amountCtrl.dispose();
    commentCtrl.dispose();
    category.dispose();
    date.dispose();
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
          const Text('Новый расход', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          TextField(
            controller: amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(hintText: 'Сумма (например 12.50)'),
          ),
          const SizedBox(height: 12),
          ValueListenableBuilder<ExpenseCategory>(
            valueListenable: category,
            builder: (context, c, _) {
              return DropdownButtonFormField<ExpenseCategory>(
                initialValue: c,
                items: ExpenseCategory.values
                    .map((e) => DropdownMenuItem(value: e, child: Text(e.label)))
                    .toList(growable: false),
                onChanged: (v) => category.value = v ?? category.value,
                decoration: const InputDecoration(labelText: 'Категория'),
              );
            },
          ),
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
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(DateTimeUtils.yMd(d)),
              );
            },
          ),
          const SizedBox(height: 12),
          TextField(controller: commentCtrl, decoration: const InputDecoration(hintText: 'Комментарий (опционально)')),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () async {
              final raw = amountCtrl.text.trim().replaceAll(',', '.');
              final val = double.tryParse(raw);
              if (val == null || val <= 0) return;
              final cents = (val * 100).round();
              await widget.vm.add(
                amountCents: cents,
                category: category.value,
                date: date.value,
                comment: commentCtrl.text,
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

