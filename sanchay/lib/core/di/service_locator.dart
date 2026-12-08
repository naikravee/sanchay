
import 'package:get_it/get_it.dart';

import '../database/app_database.dart';

// Repository contracts
import '../../features/Expenses/domain/repositories/category_repository.dart';
import '../../features/Expenses/domain/expense_repo.dart';
import '../../features/Income/domain/repositories/monthly_income_repository.dart';

// Repository implementations
import '../../features/Expenses/data/repositories/category_repository_impl.dart';
import '../../features/Expenses/data/repositories/expense_repository_impl.dart';
import '../../features/Income/data/repositories/monthly_income_repository_impl.dart';

// Expense use cases
import '../../features/Expenses/domain/usecases/add_expense_usecase.dart';
import '../../features/Expenses/domain/usecases/update_expense_usecase.dart';
import '../../features/Expenses/domain/usecases/delete_expense_usecase.dart';
import '../../features/Expenses/domain/usecases/get_expense_usecase.dart';

// Category use cases
import '../../features/Expenses/domain/usecases/get_categories_usecase.dart';
import '../../features/Expenses/domain/usecases/add_category_usecase.dart';
import '../../features/Expenses/domain/usecases/update_category_usecase.dart';
import '../../features/Expenses/domain/usecases/delete_category_usecase.dart';

// Monthly income use cases
import '../../features/Income/domain/usecases/get_monthly_income_usecase.dart';
import '../../features/Income/domain/usecases/save_monthly_income_usecase.dart';
import '../../features/Income/domain/usecases/delete_monthly_income_usecase.dart';

// BLoC
import '../../features/Expenses/presentation/bloc/expense_bloc.dart';

final getIt = GetIt.instance;

void setupDependencies(AppDatabase database) {
  // Database
  getIt.registerSingleton<AppDatabase>(database);

  // Repositories
  getIt.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(getIt<AppDatabase>()),
  );

  getIt.registerLazySingleton<ExpenseRepository>(
    () => ExpenseRepositoryImpl(getIt<AppDatabase>()),
  );

  getIt.registerLazySingleton<MonthlyIncomeRepository>(
    () => MonthlyIncomeRepositoryImpl(getIt<AppDatabase>()),
  );

  // Expense use cases
  getIt.registerFactory(
    () => AddExpenseUseCase(getIt<ExpenseRepository>()),
  );

  getIt.registerFactory(
    () => UpdateExpenseUseCase(getIt<ExpenseRepository>()),
  );

  getIt.registerFactory(
    () => DeleteExpenseUseCase(getIt<ExpenseRepository>()),
  );

  getIt.registerFactory(
    () => GetExpensesUseCase(getIt<ExpenseRepository>()),
  );

  // Category use cases
  getIt.registerFactory(
    () => GetCategoriesUseCase(getIt<CategoryRepository>()),
  );

  getIt.registerFactory(
    () => AddCategoryUseCase(getIt<CategoryRepository>()),
  );

  getIt.registerFactory(
    () => UpdateCategoryUseCase(getIt<CategoryRepository>()),
  );

  getIt.registerFactory(
    () => DeleteCategoryUseCase(getIt<CategoryRepository>()),
  );

  // Monthly income use cases
  getIt.registerFactory(
    () => GetMonthlyIncomeUseCase(getIt<MonthlyIncomeRepository>()),
  );

  getIt.registerFactory(
    () => SaveMonthlyIncomeUseCase(getIt<MonthlyIncomeRepository>()),
  );

  getIt.registerFactory(
    () => DeleteMonthlyIncomeUseCase(getIt<MonthlyIncomeRepository>()),
  );

    // Expense BLoC
  getIt.registerFactory(
    () => ExpenseBloc(
      addExpenseUseCase: getIt<AddExpenseUseCase>(),
      updateExpenseUseCase: getIt<UpdateExpenseUseCase>(),
      deleteExpenseUseCase: getIt<DeleteExpenseUseCase>(),
      getExpensesUseCase: getIt<GetExpensesUseCase>(),
    ),
  );
}
