import 'package:objectbox/objectbox.dart';

@Entity()
final class ExpenseDto {
  ExpenseDto({
    this.id = 0,
    required this.amountCents,
    required this.categoryIndex,
    required this.dateMs,
    this.comment = '',
  });

  @Id()
  int id;

  int amountCents;
  int categoryIndex;
  int dateMs;
  String comment;
}

