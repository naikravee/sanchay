
sealed class DashboardEvent {
  const DashboardEvent();
}

class LoadDashboard extends DashboardEvent {
  final DateTime? month;

  const LoadDashboard({this.month});
}

class ChangeDashboardMonth extends DashboardEvent {
  final DateTime month;

  const ChangeDashboardMonth(this.month);
}
