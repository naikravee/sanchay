import 'package:get_it/get_it.dart';

import '../database/app_database.dart';

// Repository contracts
import '../../features/Expenses/domain/repositories/category_repository.dart';
import '../../features/Expenses/domain/expense_repo.dart';
import '../../features/Income/domain/repositories/monthly_income_repository.dart';
import '../../features/Login/domain/repositories/user_repository.dart';
import '../../features/Settings/domain/repositories/monthly_budget_repository.dart';

// Repository implementations
import '../../features/Expenses/data/repositories/category_repository_impl.dart';
import '../../features/Expenses/data/repositories/expense_repository_impl.dart';
import '../../features/Income/data/repositories/monthly_income_repository_impl.dart';
import '../../features/Login/data/repositories/user_repository_impl.dart';
import '../../features/Settings/data/repositories/monthly_budget_repository_impl.dart';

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

// Monthly budget use cases
import '../../features/Settings/domain/usecases/get_monthly_budget_usecase.dart';
import '../../features/Settings/domain/usecases/save_monthly_budget_usecase.dart';
import '../../features/Settings/domain/usecases/delete_monthly_budget_usecase.dart';

// User use cases
import '../../features/Login/domain/usecases/get_current_user_usecase.dart';
import '../../features/Login/domain/usecases/create_user_usecase.dart';

// Dashboard use case
import '../../features/Dashboard/domain/usecases/dashboard_summary_usecase.dart';

// Insights use cases
import '../../features/Insights/domain/usecases/get_insights_summary_usecase.dart';

// BLoC
import '../../features/Expenses/presentation/bloc/expense_bloc.dart';
import '../../features/Login/presentation/bloc/user_bloc.dart';
import '../../features/Dashboard/presentation/bloc/dashboard_bloc.dart';
import '../../features/Income/presentation/bloc/monthly_income_bloc.dart';
import '../../features/Settings/presentation/bloc/monthly_budget_bloc.dart';
import '../../features/Insights/presentation/bloc/insights_bloc.dart';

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

  getIt.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(getIt<AppDatabase>()),
  );

  getIt.registerLazySingleton<MonthlyBudgetRepository>(
    () => MonthlyBudgetRepositoryImpl(getIt<AppDatabase>()),
  );

  // Expense use cases
  getIt.registerFactory(() => AddExpenseUseCase(getIt<ExpenseRepository>()));

  getIt.registerFactory(() => UpdateExpenseUseCase(getIt<ExpenseRepository>()));

  getIt.registerFactory(() => DeleteExpenseUseCase(getIt<ExpenseRepository>()));

  getIt.registerFactory(() => GetExpensesUseCase(getIt<ExpenseRepository>()));

  // Category use cases
  getIt.registerFactory(
    () => GetCategoriesUseCase(getIt<CategoryRepository>()),
  );

  // Dashboard use case
  getIt.registerFactory(
    () => GetDashboardSummaryUseCase(getIt<ExpenseRepository>()),
  );

  getIt.registerFactory(() => AddCategoryUseCase(getIt<CategoryRepository>()));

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

  // User use cases
  getIt.registerFactory(() => GetCurrentUserUseCase(getIt<UserRepository>()));

  getIt.registerFactory(() => CreateUserUseCase(getIt<UserRepository>()));

  // Monthly budget use cases
  getIt.registerFactory(
    () => GetMonthlyBudgetUseCase(getIt<MonthlyBudgetRepository>()),
  );

  getIt.registerFactory(
    () => SaveMonthlyBudgetUseCase(getIt<MonthlyBudgetRepository>()),
  );

  getIt.registerFactory(
    () => DeleteMonthlyBudgetUseCase(getIt<MonthlyBudgetRepository>()),
  );

  // Insights use case
  getIt.registerFactory(
    () => GetInsightsSummaryUseCase(getIt<ExpenseRepository>()),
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

  // User BLoC
  getIt.registerFactory(
    () => UserBloc(
      getCurrentUserUseCase: getIt<GetCurrentUserUseCase>(),
      createUserUseCase: getIt<CreateUserUseCase>(),
    ),
  );

  // Dashboard BLoC
  getIt.registerFactory(
    () => DashboardBloc(
      getCurrentUserUseCase: getIt<GetCurrentUserUseCase>(),
      getDashboardSummaryUseCase: getIt<GetDashboardSummaryUseCase>(),
      getCategoriesUseCase: getIt<GetCategoriesUseCase>(),
    ),
  );

  // Monthly Income BLoC
  getIt.registerFactory<MonthlyIncomeBloc>(
    () => MonthlyIncomeBloc(
      getMonthlyIncomeUseCase: getIt<GetMonthlyIncomeUseCase>(),
      saveMonthlyIncomeUseCase: getIt<SaveMonthlyIncomeUseCase>(),
      deleteMonthlyIncomeUseCase: getIt<DeleteMonthlyIncomeUseCase>(),
    ),
  );

  // Monthly Budget BLoC
  getIt.registerFactory<MonthlyBudgetBloc>(
    () => MonthlyBudgetBloc(
      getMonthlyBudgetUseCase: getIt<GetMonthlyBudgetUseCase>(),
      saveMonthlyBudgetUseCase: getIt<SaveMonthlyBudgetUseCase>(),
      deleteMonthlyBudgetUseCase: getIt<DeleteMonthlyBudgetUseCase>(),
    ),
  );

  // Insights BLoC
  getIt.registerFactory<InsightsBloc>(
    () => InsightsBloc(
      getCurrentUserUseCase: getIt<GetCurrentUserUseCase>(),
      getInsightsSummaryUseCase: getIt<GetInsightsSummaryUseCase>(),
      getCategoriesUseCase: getIt<GetCategoriesUseCase>(),
    ),
  );
}
