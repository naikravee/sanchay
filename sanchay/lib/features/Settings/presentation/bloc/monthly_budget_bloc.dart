import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_monthly_budget_usecase.dart';
import '../../domain/usecases/save_monthly_budget_usecase.dart';
import '../../domain/usecases/delete_monthly_budget_usecase.dart';
import 'monthly_budget_event.dart';
import 'monthly_budget_state.dart';

class MonthlyBudgetBloc
    extends Bloc<MonthlyBudgetEvent, MonthlyBudgetState> {
  final GetMonthlyBudgetUseCase getMonthlyBudgetUseCase;
  final SaveMonthlyBudgetUseCase saveMonthlyBudgetUseCase;
  final DeleteMonthlyBudgetUseCase deleteMonthlyBudgetUseCase;

  MonthlyBudgetBloc({
    required this.getMonthlyBudgetUseCase,
    required this.saveMonthlyBudgetUseCase,
    required this.deleteMonthlyBudgetUseCase,
  }) : super(MonthlyBudgetInitial()) {
    on<LoadMonthlyBudget>(_onLoad);
    on<SaveMonthlyBudget>(_onSave);
    on<DeleteMonthlyBudget>(_onDelete);
  }

  Future<void> _onLoad(
    LoadMonthlyBudget event,
    Emitter<MonthlyBudgetState> emit,
  ) async {
    emit(MonthlyBudgetLoading());

    try {
      final budget = await getMonthlyBudgetUseCase(
        event.userId,
        event.month,
      );
      emit(MonthlyBudgetLoaded(budget));
    } catch (e) {
      emit(MonthlyBudgetError(e.toString()));
    }
  }

  Future<void> _onSave(
    SaveMonthlyBudget event,
    Emitter<MonthlyBudgetState> emit,
  ) async {
    emit(MonthlyBudgetLoading());

    try {
      await saveMonthlyBudgetUseCase(event.budget);

      final budget = await getMonthlyBudgetUseCase(
        event.budget.userId,
        event.budget.budgetMonth,
      );

      emit(MonthlyBudgetLoaded(budget));
    } catch (e) {
      emit(MonthlyBudgetError(e.toString()));
    }
  }

  Future<void> _onDelete(
    DeleteMonthlyBudget event,
    Emitter<MonthlyBudgetState> emit,
  ) async {
    emit(MonthlyBudgetLoading());

    try {
      await deleteMonthlyBudgetUseCase(
        event.userId,
        event.month,
      );
      emit(MonthlyBudgetLoaded(null));
    } catch (e) {
      emit(MonthlyBudgetError(e.toString()));
    }
  }
}