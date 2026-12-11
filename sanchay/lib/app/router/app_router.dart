import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/service_locator.dart';
import '../../features/Login/presentation/bloc/user_bloc.dart';
import '../../features/Login/presentation/bloc/user_event.dart';
import '../../features/Login/presentation/pages/user_gate_screen.dart';
import '../../features/Expenses/presentation/pages/add_expense_screen.dart';
import '../../features/Expenses/presentation/pages/transactions_screen.dart';
import '../app-home/app_home.dart';
import 'route_names.dart';
import 'route_paths.dart';
import '../../features/Expenses/domain/entities/expense_entity.dart';
import '../../features/Income/presentation/pages/monthly_income_screen.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: RoutePaths.home,
    routes: [
      GoRoute(
        path: RoutePaths.home,
        name: RouteNames.home,
        builder: (context, state) {
          return BlocProvider(
            create: (_) => getIt<UserBloc>()..add(const CheckUserStatus()),
            child: const UserGateScreen(),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.dashboard,
        name: RouteNames.dashboard,
        builder: (context, state) => const AppHome(),
      ),
      GoRoute(
        path: RoutePaths.addExpense,
        name: RouteNames.addExpense,
        builder: (context, state) {
          final expense = state.extra as ExpenseEntity?;

          return AddExpenseScreen(expense: expense);
        },
      ),
      GoRoute(
        path: RoutePaths.transactions,
        name: RouteNames.transactions,
        builder: (context, state) => const TransactionsScreen(),
      ),
      GoRoute(
        path: RoutePaths.monthlyIncome,
        builder: (context, state) => const MonthlyIncomeScreen(),
      ),
    ],
  );
}
