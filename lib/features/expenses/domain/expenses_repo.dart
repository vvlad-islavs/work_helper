import 'package:work_helper/features/expenses/expenses.dart';

abstract interface class ExpensesRepo {
  Stream<List<Expense>> watchAll();

  Future<int> add({
    required int amountCents,
    required ExpenseCategory category,
    required DateTime date,
    required String comment,
  });

  Future<void> delete({required int id});
}

