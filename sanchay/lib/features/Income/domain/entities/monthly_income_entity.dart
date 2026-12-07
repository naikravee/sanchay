
class MonthlyIncomeEntity {
  final String incomeId;
  final String userId;
  final DateTime incomeMonth;
  final int amount; // Paise
  final String? source;
  final String? note;

  const MonthlyIncomeEntity({
    required this.incomeId,
    required this.userId,
    required this.incomeMonth,
    required this.amount,
    this.source,
    this.note,
  });
}
