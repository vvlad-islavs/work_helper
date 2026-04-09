import 'package:work_helper/features/expenses/expenses.dart';

final class ExpenseMapper {
  static Expense toDomain(ExpenseDto dto) {
    final idx = dto.categoryIndex.clamp(0, ExpenseCategory.values.length - 1);
    return Expense(
      id: dto.id,
      amountCents: dto.amountCents,
      category: ExpenseCategory.values[idx],
      date: DateTime.fromMillisecondsSinceEpoch(dto.dateMs),
      comment: dto.comment,
    );
  }
}

