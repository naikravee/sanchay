
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/service_locator.dart';
import '../../../Login/domain/usecases/get_current_user_usecase.dart';
import '../../domain/entities/monthly_budget_entity.dart';
import '../bloc/monthly_budget_bloc.dart';
import '../bloc/monthly_budget_event.dart';
import '../bloc/monthly_budget_state.dart';

class MonthlyBudgetScreen extends StatefulWidget {
  const MonthlyBudgetScreen({super.key});

  @override
  State<MonthlyBudgetScreen> createState() => _MonthlyBudgetScreenState();
}

class _MonthlyBudgetScreenState extends State<MonthlyBudgetScreen> {
  late final MonthlyBudgetBloc _bloc;
  final GetCurrentUserUseCase _getCurrentUserUseCase =
      getIt<GetCurrentUserUseCase>();

  final _amountController = TextEditingController();

  DateTime _selectedMonth = DateTime.now();
  String? _userId;
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    _bloc = getIt<MonthlyBudgetBloc>();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final user = await _getCurrentUserUseCase();

      if (!mounted) return;

      if (user == null) {
        setState(() => _isInitializing = false);
        return;
      }

      setState(() {
        _userId = user.userId;
        _isInitializing = false;
      });

      _loadBudget();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isInitializing = false);
    }
  }

  void _loadBudget() {
    final userId = _userId;
    if (userId == null) return;

    _bloc.add(
      LoadMonthlyBudget(
        userId,
        DateTime(_selectedMonth.year, _selectedMonth.month),
      ),
    );
  }

  void _saveBudget(MonthlyBudgetEntity? existingBudget) {
    final amountInRupees = double.tryParse(
      _amountController.text.trim(),
    );

    if (amountInRupees == null || amountInRupees <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid budget amount.')),
      );
      return;
    }

    final budget = MonthlyBudgetEntity(
      budgetId: existingBudget?.budgetId ??
          'bud_${DateTime.now().microsecondsSinceEpoch}',
      userId: _userId!,
      budgetMonth: DateTime(_selectedMonth.year, _selectedMonth.month),
      amount: (amountInRupees * 100).round(),
      createdAt: existingBudget?.createdAt ?? DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );

    _bloc.add(SaveMonthlyBudget(budget));
  }

  @override
  void dispose() {
    _bloc.close();
    _amountController.dispose();
    super.dispose();
  }

  String get _monthLabel {
    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December',
    ];

    return '${months[_selectedMonth.month - 1]} ${_selectedMonth.year}';
  }

  void _changeMonth(int offset) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + offset,
      );
    });

    _loadBudget();
  }

  Future<void> _confirmDelete() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete monthly budget?'),
        content: const Text(
          'Are you sure you want to delete the budget recorded for this month?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true && mounted) {
      _bloc.add(DeleteMonthlyBudget(_userId!, _selectedMonth));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Monthly Budget'),
          centerTitle: false,
        ),
        body: _isInitializing
            ? const Center(child: CircularProgressIndicator())
            : _userId == null
                ? const Center(child: Text('Unable to load user details.'))
                : Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () => _changeMonth(-1),
                              icon: const Icon(Icons.chevron_left),
                            ),
                            Text(
                              _monthLabel,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            IconButton(
                              onPressed: () => _changeMonth(1),
                              icon: const Icon(Icons.chevron_right),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Expanded(
                          child: BlocListener<MonthlyBudgetBloc,
                              MonthlyBudgetState>(
                            listener: (context, state) {
                              if (state is MonthlyBudgetLoaded) {
                                final budget = state.budget;
                                _amountController.text = budget == null
                                    ? ''
                                    : (budget.amount / 100)
                                        .toStringAsFixed(2);
                              }
                            },
                            child: BlocBuilder<MonthlyBudgetBloc,
                                MonthlyBudgetState>(
                              builder: (context, state) {
                                if (state is MonthlyBudgetLoading ||
                                    state is MonthlyBudgetInitial) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }

                                if (state is MonthlyBudgetError) {
                                  return Center(
                                    child: Text(state.message),
                                  );
                                }

                                if (state is MonthlyBudgetLoaded) {
                                  final budget = state.budget;

                                  return SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (budget != null) ...[
                                          Card(
                                            child: ListTile(
                                              title: const Text(
                                                'Recorded monthly budget',
                                              ),
                                              subtitle: Text(
                                                '₹${(budget.amount / 100).toStringAsFixed(2)}',
                                              ),
                                              trailing: IconButton(
                                                icon: const Icon(
                                                  Icons.delete_outline,
                                                ),
                                                onPressed: _confirmDelete,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 24),
                                        ],
                                        _buildBudgetForm(budget),
                                      ],
                                    ),
                                  );
                                }

                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildBudgetForm(MonthlyBudgetEntity? budget) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          budget == null ? 'Set monthly budget' : 'Update monthly budget',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              RegExp(r'^\d*\.?\d{0,2}'),
            ),
          ],
          decoration: const InputDecoration(
            labelText: 'Monthly spending limit',
            prefixText: '₹ ',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => _saveBudget(budget),
            child: Text(
              budget == null ? 'Save Budget' : 'Update Budget',
            ),
          ),
        ),
      ],
    );
  }
}
