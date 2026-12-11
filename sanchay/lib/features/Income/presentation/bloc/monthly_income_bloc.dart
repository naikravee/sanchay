
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_monthly_income_usecase.dart';
import '../../domain/usecases/save_monthly_income_usecase.dart';
import '../../domain/usecases/delete_monthly_income_usecase.dart';

import 'monthly_income_event.dart';
import 'monthly_income_state.dart';

class MonthlyIncomeBloc
    extends Bloc<MonthlyIncomeEvent, MonthlyIncomeState> {
  final GetMonthlyIncomeUseCase getMonthlyIncomeUseCase;
  final SaveMonthlyIncomeUseCase saveMonthlyIncomeUseCase;
  final DeleteMonthlyIncomeUseCase deleteMonthlyIncomeUseCase;

  MonthlyIncomeBloc({
    required this.getMonthlyIncomeUseCase,
    required this.saveMonthlyIncomeUseCase,
    required this.deleteMonthlyIncomeUseCase,
  }) : super(const MonthlyIncomeInitial()) {
    on<LoadMonthlyIncome>(_onLoadMonthlyIncome);
    on<SaveMonthlyIncome>(_onSaveMonthlyIncome);
    on<DeleteMonthlyIncome>(_onDeleteMonthlyIncome);
  }

  Future<void> _onLoadMonthlyIncome(
    LoadMonthlyIncome event,
    Emitter<MonthlyIncomeState> emit,
  ) async {
    emit(const MonthlyIncomeLoading());

    try {
      final income = await getMonthlyIncomeUseCase(
        userId: event.userId,
        month: event.month,
      );

      emit(MonthlyIncomeLoaded(income));
    } catch (e) {
      emit(MonthlyIncomeError(e.toString()));
    }
  }

  Future<void> _onSaveMonthlyIncome(
    SaveMonthlyIncome event,
    Emitter<MonthlyIncomeState> emit,
  ) async {
    emit(const MonthlyIncomeLoading());

    try {
      await saveMonthlyIncomeUseCase(event.income);

      final income = await getMonthlyIncomeUseCase(
        userId: event.income.userId,
        month: event.income.incomeMonth,
      );

      emit(MonthlyIncomeLoaded(income));
    } catch (e) {
      emit(MonthlyIncomeError(e.toString()));
    }
  }

  Future<void> _onDeleteMonthlyIncome(
    DeleteMonthlyIncome event,
    Emitter<MonthlyIncomeState> emit,
  ) async {
    emit(const MonthlyIncomeLoading());

    try {
      await deleteMonthlyIncomeUseCase(
        userId: event.userId,
        month: event.month,
      );

      emit(const MonthlyIncomeLoaded(null));
    } catch (e) {
      emit(MonthlyIncomeError(e.toString()));
    }
  }
}
