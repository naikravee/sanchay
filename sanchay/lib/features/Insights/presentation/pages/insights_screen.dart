import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/insights_bloc.dart';
import '../bloc/insights_event.dart';
import '../bloc/insights_state.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _InsightsView();
  }
}

class _InsightsView extends StatelessWidget {
  const _InsightsView();

  String _formatCurrency(int paise) {
    final rupees = paise / 100;
    return '₹${rupees.toStringAsFixed(2)}';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: BlocBuilder<InsightsBloc, InsightsState>(
        builder: (context, state) {
          if (state is InsightsLoading || state is InsightsInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is InsightsError) {
            return Center(child: Text(state.message));
          }

          if (state is! InsightsLoaded) {
            return const SizedBox.shrink();
          }

          final summary = state.summary;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () {
                      context.read<InsightsBloc>().add(
                        ChangeInsightsMonth(
                          DateTime(
                            state.selectedMonth.year,
                            state.selectedMonth.month - 1,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text(
                    _monthName(state.selectedMonth),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  IconButton(
                    onPressed: () {
                      final nextMonth = DateTime(
                        state.selectedMonth.year,
                        state.selectedMonth.month + 1,
                      );

                      if (!nextMonth.isAfter(
                        DateTime(DateTime.now().year, DateTime.now().month),
                      )) {
                        context.read<InsightsBloc>().add(
                          ChangeInsightsMonth(nextMonth),
                        );
                      }
                    },
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total spent'),
                      const SizedBox(height: 8),
                      Text(
                        _formatCurrency(summary.totalSpent),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _Metric(
                            label: 'Transactions',
                            value: '${summary.transactionCount}',
                          ),
                          _Metric(
                            label: 'Daily average',
                            value: _formatCurrency(summary.dailyAverage),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Spending by category',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: summary.categoryTotals.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: Text('No expenses this month')),
                        )
                      : Column(
                          children: [
                            SizedBox(
                              height: 200,
                              child: PieChart(
                                PieChartData(
                                  sectionsSpace: 3,
                                  centerSpaceRadius: 45,
                                  sections: summary.categoryTotals.entries.map((
                                    entry,
                                  ) {
                                    final colors = [
                                      const Color(0xFF55476F),
                                      const Color(0xFF8C78B5),
                                      const Color(0xFFB5A5D0),
                                      const Color(0xFFD5CBE4),
                                      const Color(0xFF78658F),
                                      const Color(0xFFA394B9),
                                      const Color(0xFFCEC2DB),
                                      const Color(0xFF9B8AB5),
                                    ];

                                    final entries = summary
                                        .categoryTotals
                                        .entries
                                        .toList();
                                    final index = entries.indexOf(entry);

                                    return PieChartSectionData(
                                      value: entry.value.toDouble(),
                                      color: colors[index % colors.length],
                                      title: '',
                                      radius: 55,
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            ...summary.categoryTotals.entries.map((entry) {
                              final name =
                                  state.categoryNames[entry.key] ?? 'Other';
                              final percentage = summary.totalSpent == 0
                                  ? 0
                                  : entry.value * 100 / summary.totalSpent;

                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(child: Text(name)),
                                    Text('${percentage.toStringAsFixed(1)}%'),
                                    const SizedBox(width: 12),
                                    Text(_formatCurrency(entry.value)),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Daily spending',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: summary.dailyTotals.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: Text('No daily spending data')),
                        )
                      : SizedBox(
                          height: 220,
                          child: LineChart(
                            LineChartData(
                              minY: 0,
                              gridData: const FlGridData(show: true),
                              borderData: FlBorderData(show: false),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    interval: 5,
                                    getTitlesWidget: (value, meta) {
                                      return Text(
                                        value.toInt().toString(),
                                        style: const TextStyle(fontSize: 10),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              lineBarsData: [
                                LineChartBarData(
                                  isCurved: true,
                                  color: const Color(0xFF55476F),
                                  barWidth: 3,
                                  dotData: const FlDotData(show: false),
                                  spots: [
                                    for (
                                      var day = 1;
                                      day <=
                                          DateTime(
                                            state.selectedMonth.year,
                                            state.selectedMonth.month + 1,
                                            0,
                                          ).day;
                                      day++
                                    )
                                      FlSpot(
                                        day.toDouble(),
                                        (summary.dailyTotals[day] ?? 0) / 100,
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Month comparison',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Builder(
                    builder: (context) {
                      final difference =
                          summary.totalSpent - summary.previousMonthTotal;

                      final percentage = summary.previousMonthTotal == 0
                          ? null
                          : difference.abs() * 100 / summary.previousMonthTotal;

                      final message = summary.previousMonthTotal == 0
                          ? 'No previous month spending data'
                          : difference > 0
                          ? 'Spending increased by ${percentage!.toStringAsFixed(1)}%'
                          : difference < 0
                          ? 'Spending decreased by ${percentage!.toStringAsFixed(1)}%'
                          : 'Spending is unchanged';

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Previous month: ${_formatCurrency(summary.previousMonthTotal)}',
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Current month: ${_formatCurrency(summary.totalSpent)}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          Text(message),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;

  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}
