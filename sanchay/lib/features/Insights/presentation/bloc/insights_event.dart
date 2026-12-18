abstract class InsightsEvent {}

class LoadInsights extends InsightsEvent {
  final DateTime month;

  LoadInsights(this.month);
}

class ChangeInsightsMonth extends InsightsEvent {
  final DateTime month;

  ChangeInsightsMonth(this.month);
}