import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Expenses/domain/usecases/get_categories_usecase.dart';
import '../../../Login/domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/get_insights_summary_usecase.dart';
import 'insights_event.dart';
import 'insights_state.dart';

class InsightsBloc extends Bloc<InsightsEvent, InsightsState> {
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final GetInsightsSummaryUseCase _getInsightsSummaryUseCase;
  final GetCategoriesUseCase _getCategoriesUseCase;

  InsightsBloc({
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required GetInsightsSummaryUseCase getInsightsSummaryUseCase,
    required GetCategoriesUseCase getCategoriesUseCase,
  })  : _getCurrentUserUseCase = getCurrentUserUseCase,
        _getInsightsSummaryUseCase = getInsightsSummaryUseCase,
        _getCategoriesUseCase = getCategoriesUseCase,
        super(InsightsInitial()) {
    on<LoadInsights>(_onLoadInsights);
    on<ChangeInsightsMonth>(_onChangeInsightsMonth);
  }

  Future<void> _onLoadInsights(
    LoadInsights event,
    Emitter<InsightsState> emit,
  ) async {
    await _loadInsights(event.month, emit);
  }

  Future<void> _onChangeInsightsMonth(
    ChangeInsightsMonth event,
    Emitter<InsightsState> emit,
  ) async {
    await _loadInsights(event.month, emit);
  }

  Future<void> _loadInsights(
    DateTime month,
    Emitter<InsightsState> emit,
  ) async {
    emit(InsightsLoading());

    try {
      final user = await _getCurrentUserUseCase();

      if (user == null) {
        throw StateError('No local user found.');
      }

      final selectedMonth = DateTime(month.year, month.month);

      final summary = await _getInsightsSummaryUseCase(
        userId: user.userId,
        month: selectedMonth,
      );

      final categories = await _getCategoriesUseCase();

      final categoryNames = {
        for (final category in categories)
          category.categoryId: category.name,
      };

      emit(
        InsightsLoaded(
          selectedMonth: selectedMonth,
          summary: summary,
          categoryNames: categoryNames,
        ),
      );
    } catch (e) {
      emit(InsightsError(e.toString()));
    }
  }
}