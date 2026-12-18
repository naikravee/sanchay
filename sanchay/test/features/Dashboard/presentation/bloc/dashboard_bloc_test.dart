import 'package:flutter_test/flutter_test.dart';
import 'package:sanchay/features/Dashboard/domain/usecases/dashboard_summary_usecase.dart';
import 'package:sanchay/features/Dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:sanchay/features/Dashboard/presentation/bloc/dashboard_event.dart';
import 'package:sanchay/features/Dashboard/presentation/bloc/dashboard_state.dart';
import 'package:sanchay/features/Login/domain/entities/user_entity.dart';
import 'package:sanchay/features/Login/domain/usecases/get_current_user_usecase.dart';
import 'package:sanchay/features/Login/domain/repositories/user_repository.dart';
import 'package:sanchay/features/Expenses/domain/expense_repo.dart';
import 'package:sanchay/features/Expenses/domain/entities/expense_entity.dart';
import 'package:sanchay/features/Expenses/domain/entities/category_entity.dart';
import 'package:sanchay/features/Expenses/domain/repositories/category_repository.dart';
import 'package:sanchay/features/Expenses/domain/usecases/get_categories_usecase.dart';

class FakeUserRepository implements UserRepository {
  final UserEntity? user;

  FakeUserRepository(this.user);

  @override
  Future<UserEntity?> getCurrentUser() async => user;

  @override
  Future<void> createUser(UserEntity user) async {}
}

class FakeCategoryRepository implements CategoryRepository {
  @override
  Future<List<CategoryEntity>> getCategories() async => [];

  @override
  Future<void> addCategory(CategoryEntity category) async {}

  @override
  Future<void> updateCategory(CategoryEntity category) async {}

  @override
  Future<void> deleteCategory(String categoryId) async {}
}

class FakeExpenseRepository implements ExpenseRepository {
  bool shouldFail = false;

  @override
  Future<List<ExpenseEntity>> getExpensesForDateRange({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (shouldFail) {
      throw Exception('Failed to load expenses');
    }

    return [];
  }

  @override
  Future<void> addExpense(ExpenseEntity expense) async {}

  @override
  Future<List<ExpenseEntity>> getExpenses() async => [];

  @override
  Future<void> updateExpense(ExpenseEntity expense) async {}

  @override
  Future<void> deleteExpense(String expenseId) async {}
}

void main() {
  final testUser = UserEntity(
    userId: 'usr_test',
    username: 'Test User',
    createdAt: DateTime(2026, 1, 1),
  );

  group('DashboardBloc', () {
    test('loads dashboard successfully', () async {
      final userRepository = FakeUserRepository(testUser);
      final expenseRepository = FakeExpenseRepository();

      final bloc = DashboardBloc(
        getCurrentUserUseCase: GetCurrentUserUseCase(userRepository),
        getDashboardSummaryUseCase: GetDashboardSummaryUseCase(
          expenseRepository,
        ),
        getCategoriesUseCase: GetCategoriesUseCase(FakeCategoryRepository()),
      );

      bloc.add(LoadDashboard(month: DateTime(2026, 12)));

      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(bloc.state, isA<DashboardLoaded>());

      final state = bloc.state as DashboardLoaded;

      expect(state.username, 'Test User');
      expect(state.selectedMonth, DateTime(2026, 12));
      expect(state.summary.totalSpent, 0);
      expect(state.summary.transactionCount, 0);

      await bloc.close();
    });

    test('returns error when local user does not exist', () async {
      final userRepository = FakeUserRepository(null);
      final expenseRepository = FakeExpenseRepository();

      final bloc = DashboardBloc(
        getCurrentUserUseCase: GetCurrentUserUseCase(userRepository),
        getDashboardSummaryUseCase: GetDashboardSummaryUseCase(
          expenseRepository,
        ),
        getCategoriesUseCase: GetCategoriesUseCase(FakeCategoryRepository()),
      );

      bloc.add(const LoadDashboard());

      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(bloc.state, isA<DashboardError>());

      await bloc.close();
    });

    test('returns error when expense loading fails', () async {
      final userRepository = FakeUserRepository(testUser);
      final expenseRepository = FakeExpenseRepository()..shouldFail = true;

      final bloc = DashboardBloc(
        getCurrentUserUseCase: GetCurrentUserUseCase(userRepository),
        getDashboardSummaryUseCase: GetDashboardSummaryUseCase(
          expenseRepository,
        ),
        getCategoriesUseCase: GetCategoriesUseCase(FakeCategoryRepository()),
      );

      bloc.add(const LoadDashboard());

      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(bloc.state, isA<DashboardError>());

      await bloc.close();
    });
  });
}
