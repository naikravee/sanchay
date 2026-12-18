import '../../domain/entities/insights_summary_entity.dart';

abstract class InsightsState {}

class InsightsInitial extends InsightsState {}

class InsightsLoading extends InsightsState {}

class InsightsLoaded extends InsightsState {
  final DateTime selectedMonth;
  final InsightsSummaryEntity summary;
  final Map<String, String> categoryNames;

  InsightsLoaded({
    required this.selectedMonth,
    required this.summary,
    required this.categoryNames,
  });
}

class InsightsError extends InsightsState {
  final String message;

  InsightsError(this.message);
}