
import '../../../Expenses/domain/entities/category_entity.dart';
import '../../domain/entities/dashboard_summary_entity.dart';

sealed class DashboardState {
  const DashboardState();
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  final String username;
  final DateTime selectedMonth;
  final DashboardSummaryEntity summary;
  final List<CategoryEntity> categories;

  const DashboardLoaded({
    required this.username,
    required this.selectedMonth,
    required this.summary,
    required this.categories,
  });
}

class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);
}
