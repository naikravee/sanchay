
class ExpenseEntity {
  final String expenseId;
  final String userId;
  final String categoryId;
  final DateTime expenseDate;
  final int amount; // Stored in paise
  final String? paymentMethod;
  final String? description;
  final String? note;

  const ExpenseEntity({
    required this.expenseId,
    required this.userId,
    required this.categoryId,
    required this.expenseDate,
    required this.amount,
    this.paymentMethod,
    this.description,
    this.note,
  });
}
