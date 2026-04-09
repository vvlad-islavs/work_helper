import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:work_helper/core/core.dart';
import 'package:work_helper/features/expenses/expenses.dart';

final class ExpensesVm extends ChangeNotifier {
  ExpensesVm(this._repo, this._logger) {
    _sub = _repo.watchAll().listen(_onAll);
  }

  final ExpensesRepo _repo;
  final AppLogger _logger;

  final ValueNotifier<List<Expense>> all = ValueNotifier(const []);

  StreamSubscription<List<Expense>>? _sub;

  void _onAll(List<Expense> list) {
    all.value = list;
    _logger.info('expenses.all', data: {'count': list.length});
  }

  Future<void> add({
    required int amountCents,
    required ExpenseCategory category,
    required DateTime date,
    required String comment,
  }) =>
      _repo.add(amountCents: amountCents, category: category, date: date, comment: comment);

  Future<void> delete(Expense e) => _repo.delete(id: e.id);

  List<Expense> currentMonth(DateTime now) {
    return all.value.where((e) => e.date.year == now.year && e.date.month == now.month).toList(growable: false);
  }

  int monthTotalCents(DateTime now) => currentMonth(now).fold(0, (sum, e) => sum + e.amountCents);

  Map<ExpenseCategory, int> monthByCategoryCents(DateTime now) {
    final m = <ExpenseCategory, int>{};
    for (final e in currentMonth(now)) {
      m[e.category] = (m[e.category] ?? 0) + e.amountCents;
    }
    return m;
  }

  @override
  void dispose() {
    _sub?.cancel();
    all.dispose();
    super.dispose();
  }
}

