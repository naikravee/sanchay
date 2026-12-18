
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Expenses/domain/usecases/get_categories_usecase.dart';
import '../../../Login/domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/dashboard_summary_usecase.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final GetDashboardSummaryUseCase _getDashboardSummaryUseCase;
  final GetCategoriesUseCase _getCategoriesUseCase;

  DashboardBloc({
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required GetDashboardSummaryUseCase getDashboardSummaryUseCase,
    required GetCategoriesUseCase getCategoriesUseCase,
  })  : _getCurrentUserUseCase = getCurrentUserUseCase,
        _getDashboardSummaryUseCase = getDashboardSummaryUseCase,
        _getCategoriesUseCase = getCategoriesUseCase,
        super(const DashboardInitial()) {
    on<LoadDashboard>(_onLoadDashboard);
    on<ChangeDashboardMonth>(_onChangeDashboardMonth);
  }

  Future<void> _onLoadDashboard(
    LoadDashboard event,
    Emitter<DashboardState> emit,
  ) async {
    await _loadDashboard(event.month ?? DateTime.now(), emit);
  }

  Future<void> _onChangeDashboardMonth(
    ChangeDashboardMonth event,
    Emitter<DashboardState> emit,
  ) async {
    await _loadDashboard(event.month, emit);
  }

  Future<void> _loadDashboard(
    DateTime month,
    Emitter<DashboardState> emit,
  ) async {
    emit(const DashboardLoading());

    try {
      final user = await _getCurrentUserUseCase();

      if (user == null) {
        throw StateError('No local user found.');
      }

      final selectedMonth = DateTime(month.year, month.month);

      final startDate = DateTime(
        selectedMonth.year,
        selectedMonth.month,
        1,
      );

      final endDate = DateTime(
        selectedMonth.year,
        selectedMonth.month + 1,
        0,
      );

      final summary = await _getDashboardSummaryUseCase(
        userId: user.userId,
        startDate: startDate,
        endDate: endDate,
      );

      final categories = await _getCategoriesUseCase();

      emit(
        DashboardLoaded(
          username: user.username,
          selectedMonth: selectedMonth,
          summary: summary,
          categories: categories,
        ),
      );
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }
}
