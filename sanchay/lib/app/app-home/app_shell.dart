
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/service_locator.dart';
import '../../features/Dashboard/presentation/bloc/dashboard_bloc.dart';
import '../../features/Dashboard/presentation/bloc/dashboard_event.dart';
import '../../features/Dashboard/presentation/bloc/dashboard_state.dart';
import '../../features/Expenses/presentation/bloc/expense_bloc.dart';
import '../../features/Expenses/presentation/bloc/expense_event.dart';
import '../../features/Insights/presentation/bloc/insights_bloc.dart';
import '../../features/Insights/presentation/bloc/insights_event.dart';
import '../../features/Insights/presentation/bloc/insights_state.dart';
import '../router/route_paths.dart';

class AppShell extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({
    super.key,
    required this.navigationShell,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late final DashboardBloc _dashboardBloc;
  late final ExpenseBloc _expenseBloc;
  late final InsightsBloc _insightsBloc;

  @override
  void initState() {
    super.initState();

    _dashboardBloc = getIt<DashboardBloc>()..add(const LoadDashboard());
    _expenseBloc = getIt<ExpenseBloc>()..add(const LoadExpenses());
    _insightsBloc = getIt<InsightsBloc>()..add(LoadInsights(DateTime.now()));
  }

  @override
  void dispose() {
    _dashboardBloc.close();
    _expenseBloc.close();
    _insightsBloc.close();
    super.dispose();
  }

  Future<void> _addExpense() async {
    final saved = await context.push<bool>(RoutePaths.addExpense);

    if (!mounted || saved != true) return;

    final dashboardState = _dashboardBloc.state;
    final insightsState = _insightsBloc.state;

    _dashboardBloc.add(
      LoadDashboard(
        month: dashboardState is DashboardLoaded
            ? dashboardState.selectedMonth
            : null,
      ),
    );

    _expenseBloc.add(const LoadExpenses());

    _insightsBloc.add(
      LoadInsights(
        insightsState is InsightsLoaded
            ? insightsState.selectedMonth
            : DateTime.now(),
      ),
    );
  }

  void _onDestinationSelected(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.navigationShell.currentIndex;

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _dashboardBloc),
        BlocProvider.value(value: _expenseBloc),
        BlocProvider.value(value: _insightsBloc),
      ],
      child: Scaffold(
        body: widget.navigationShell,
        floatingActionButtonLocation:
            FloatingActionButtonLocation.centerDocked,
        floatingActionButton: FloatingActionButton(
          heroTag: 'bottom-nav-add-expense',
          onPressed: _addExpense,
          child: const Icon(Icons.add),
        ),
        bottomNavigationBar: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 8,
          child: SizedBox(
            height: 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDestination(
                  icon: Icons.dashboard_outlined,
                  selectedIcon: Icons.dashboard,
                  label: 'Dashboard',
                  index: 0,
                  currentIndex: currentIndex,
                ),
                _buildDestination(
                  icon: Icons.receipt_long_outlined,
                  selectedIcon: Icons.receipt_long,
                  label: 'Transactions',
                  index: 1,
                  currentIndex: currentIndex,
                ),
                const SizedBox(width: 48),
                _buildDestination(
                  icon: Icons.insights_outlined,
                  selectedIcon: Icons.insights,
                  label: 'Insights',
                  index: 2,
                  currentIndex: currentIndex,
                ),
                _buildDestination(
                  icon: Icons.settings_outlined,
                  selectedIcon: Icons.settings,
                  label: 'Settings',
                  index: 3,
                  currentIndex: currentIndex,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDestination({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required int index,
    required int currentIndex,
  }) {
    final isSelected = index == currentIndex;

    return Expanded(
      child: InkWell(
        onTap: () => _onDestinationSelected(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? selectedIcon : icon,
              color: isSelected ? Colors.deepPurple : Colors.grey,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isSelected ? Colors.deepPurple : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
