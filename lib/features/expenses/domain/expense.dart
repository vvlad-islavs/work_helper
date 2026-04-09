enum ExpenseCategory { transport, food, software, stationery, other }

final class Expense {
  const Expense({
    required this.id,
    required this.amountCents,
    required this.category,
    required this.date,
    required this.comment,
  });

  final int id;
  final int amountCents;
  final ExpenseCategory category;
  final DateTime date;
  final String comment;

  double get amount => amountCents / 100.0;
}

extension ExpenseCategoryUi on ExpenseCategory {
  String get label => switch (this) {
        ExpenseCategory.transport => 'Транспорт',
        ExpenseCategory.food => 'Еда',
        ExpenseCategory.software => 'Софт',
        ExpenseCategory.stationery => 'Канцелярия',
        ExpenseCategory.other => 'Другое',
      };
}

