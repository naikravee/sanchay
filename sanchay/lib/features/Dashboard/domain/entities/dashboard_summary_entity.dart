class DashboardSummaryEntity {
  final int totalSpent; // Paise
  final int transactionCount;
  final int dailyAverage; // Paise
  final Map<String, int> categoryTotals; // categoryId -> amount in paise

  const DashboardSummaryEntity({
    required this.totalSpent,
    required this.transactionCount,
    required this.dailyAverage,
    required this.categoryTotals,
  });
}