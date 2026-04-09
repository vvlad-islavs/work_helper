import 'dart:async';

import 'package:objectbox/objectbox.dart';

import 'package:work_helper/core/core.dart';
import 'package:work_helper/features/expenses/expenses.dart';

final class ObjectBoxExpensesRepo implements ExpensesRepo {
  ObjectBoxExpensesRepo(ObjectBoxStore store, this._logger) : _box = store.store.box<ExpenseDto>() {
    _controller = StreamController<List<Expense>>.broadcast(onListen: _emitLatest);
    _emitLatest();
  }

  final AppLogger _logger;
  final Box<ExpenseDto> _box;
  late final StreamController<List<Expense>> _controller;

  @override
  Stream<List<Expense>> watchAll() => _controller.stream;

  @override
  Future<int> add({
    required int amountCents,
    required ExpenseCategory category,
    required DateTime date,
    required String comment,
  }) async {
    final dto = ExpenseDto(
      amountCents: amountCents,
      categoryIndex: category.index,
      dateMs: DateTimeUtils.dateOnly(date).millisecondsSinceEpoch,
      comment: comment.trim(),
    );
    final id = _box.put(dto);
    _logger.info('expenses.add', data: {'id': id, 'amountCents': amountCents, 'category': category.name});
    _emitLatest();
    return id;
  }

  @override
  Future<void> delete({required int id}) async {
    _box.remove(id);
    _logger.warn('expenses.delete', data: {'id': id});
    _emitLatest();
  }

  void _emitLatest() {
    final list = _box.getAll();
    list.sort((a, b) => b.dateMs.compareTo(a.dateMs));
    _controller.add(list.map(ExpenseMapper.toDomain).toList(growable: false));
  }
}

