import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/Dashboard/presentation/bloc/dashboard_bloc.dart';
import '../../features/Dashboard/presentation/bloc/dashboard_event.dart';
import '../../features/Dashboard/presentation/bloc/dashboard_state.dart';


class AppHome extends StatelessWidget {
  const AppHome({super.key});

  @override
  Widget build(BuildContext context) {
    return const _DashboardView();
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Sanchay'), centerTitle: false),
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading || state is DashboardInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is DashboardError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 40),
                    const SizedBox(height: 12),
                    Text(state.message, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        context.read<DashboardBloc>().add(
                          const LoadDashboard(),
                        );
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is DashboardLoaded) {
            return _buildDashboard(context, state, colorScheme);
          }

          return const SizedBox.shrink();
        },
      ),

      // floatingActionButton: Column(
      //   mainAxisSize: MainAxisSize.min,
      //   crossAxisAlignment: CrossAxisAlignment.end,
      //   children: [
      //     FloatingActionButton.small(
      //       heroTag: 'settings',
      //       onPressed: () {
      //         context.push(RoutePaths.settings);
      //       },
      //       child: const Icon(Icons.settings_outlined),
      //     ),
      //     FloatingActionButton.small(
      //       heroTag: 'monthly-income',
      //       tooltip: 'Monthly Income',
      //       onPressed: () {
      //         context.push(RoutePaths.monthlyIncome);
      //       },
      //       child: const Icon(Icons.account_balance_wallet_outlined),
      //     ),
      //     const SizedBox(height: 12),
      //     FloatingActionButton.small(
      //       heroTag: 'transactions',
      //       tooltip: 'Transactions',
      //       onPressed: () {
      //         context.push(RoutePaths.transactions);
      //       },
      //       child: const Icon(Icons.receipt_long),
      //     ),
      //     const SizedBox(height: 12),
      //     FloatingActionButton.extended(
      //       heroTag: 'add-expense',
      //       onPressed: () async {
      //         final saved = await context.push<bool>(RoutePaths.addExpense);

      //         if (saved == true && context.mounted) {
      //           final bloc = context.read<DashboardBloc>();
      //           final currentState = bloc.state;

      //           bloc.add(
      //             LoadDashboard(
      //               month: currentState is DashboardLoaded
      //                   ? currentState.selectedMonth
      //                   : null,
      //             ),
      //           );
      //         }
      //       },
      //       icon: const Icon(Icons.add),
      //       label: const Text('Add Expense'),
      //     ),
      //   ],
      // ),
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    DashboardLoaded state,
    ColorScheme colorScheme,
  ) {
    final summary = state.summary;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Hello, ${state.username}!',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Here is your financial overview.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 24),

        // Month selector
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _monthName(state.selectedMonth),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            Row(
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: () {
                    final previousMonth = DateTime(
                      state.selectedMonth.year,
                      state.selectedMonth.month - 1,
                    );
                    context.read<DashboardBloc>().add(
                      ChangeDashboardMonth(previousMonth),
                    );
                  },
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  tooltip: 'Next month',
                  onPressed: () {
                    final nextMonth = DateTime(
                      state.selectedMonth.year,
                      state.selectedMonth.month + 1,
                    );
                    context.read<DashboardBloc>().add(
                      ChangeDashboardMonth(nextMonth),
                    );
                  },
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Total spending card
        Card(
          color: colorScheme.primary,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL SPENDING',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colorScheme.onPrimary.withValues(alpha: 0.8),
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _formatAmount(summary.totalSpent),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                Divider(color: colorScheme.onPrimary.withValues(alpha: 0.25)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryValue(
                        label: 'Transactions',
                        value: '${summary.transactionCount}',
                        textColor: colorScheme.onPrimary,
                      ),
                    ),
                    Expanded(
                      child: _SummaryValue(
                        label: 'Daily average',
                        value: _formatAmount(summary.dailyAverage),
                        textColor: colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        if (summary.totalSpent > 0) _buildCategoryBreakdown(context, state),

        const SizedBox(height: 24),

        if (summary.transactionCount == 0)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 40,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No expenses yet',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your transactions will appear here once you add an expense.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCategoryBreakdown(BuildContext context, DashboardLoaded state) {
    final summary = state.summary;
    final colorScheme = Theme.of(context).colorScheme;

    final categoryById = {
      for (final category in state.categories) category.categoryId: category,
    };

    final entries =
        summary.categoryTotals.entries
            .where(
              (entry) => categoryById.containsKey(entry.key) && entry.value > 0,
            )
            .toList()
          ..sort((a, b) => b.value.compareTo(a.value));

    if (entries.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Spending by Category',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            for (final entry in entries) ...[
              Builder(
                builder: (context) {
                  final category = categoryById[entry.key]!;
                  final percentage = entry.value / summary.totalSpent;

                  return Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: colorScheme.primaryContainer,
                            child: Icon(
                              _categoryIcon(category.name),
                              color: colorScheme.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              category.name,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                _formatAmount(entry.value),
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                '${(percentage * 100).toStringAsFixed(0)}%',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: percentage.clamp(0.0, 1.0),
                        minHeight: 7,
                        borderRadius: BorderRadius.circular(8),
                        backgroundColor: colorScheme.surfaceContainerHighest,
                      ),
                      const SizedBox(height: 18),
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(String name) {
    switch (name.toLowerCase()) {
      case 'food':
        return Icons.restaurant_outlined;
      case 'travel':
        return Icons.directions_car_outlined;
      case 'shopping':
        return Icons.shopping_bag_outlined;
      case 'bills':
        return Icons.receipt_long_outlined;
      case 'entertainment':
        return Icons.movie_outlined;
      case 'health':
        return Icons.health_and_safety_outlined;
      case 'education':
        return Icons.school_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  String _monthName(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[date.month - 1]} ${date.year}';
  }

  String _formatAmount(int paise) {
    final rupees = (paise / 100).toStringAsFixed(2);
    return '\u{20B9}$rupees';
  }
}

class _SummaryValue extends StatelessWidget {
  final String label;
  final String value;
  final Color textColor;

  const _SummaryValue({
    required this.label,
    required this.value,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: textColor.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}
