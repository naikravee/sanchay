import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/service_locator.dart';
import '../../../Login/domain/usecases/get_current_user_usecase.dart';
import '../bloc/monthly_income_bloc.dart';
import '../bloc/monthly_income_event.dart';
import '../bloc/monthly_income_state.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/monthly_income_entity.dart';

class MonthlyIncomeScreen extends StatefulWidget {
  const MonthlyIncomeScreen({super.key});

  @override
  State<MonthlyIncomeScreen> createState() => _MonthlyIncomeScreenState();
}

class _MonthlyIncomeScreenState extends State<MonthlyIncomeScreen> {
  late final MonthlyIncomeBloc _bloc;
  final GetCurrentUserUseCase _getCurrentUserUseCase =
      getIt<GetCurrentUserUseCase>();
  final _amountController = TextEditingController();
  final _sourceController = TextEditingController();
  final _noteController = TextEditingController();

  DateTime _selectedMonth = DateTime.now();
  String? _userId;
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    _bloc = getIt<MonthlyIncomeBloc>();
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

      _loadIncome();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isInitializing = false);
    }
  }

  void _loadIncome() {
    final userId = _userId;
    if (userId == null) return;

    _bloc.add(
      LoadMonthlyIncome(
        userId: userId,
        month: DateTime(_selectedMonth.year, _selectedMonth.month),
      ),
    );
  }

  void _saveIncome(MonthlyIncomeEntity? existingIncome) {
    final amountText = _amountController.text.trim();
    final amountInRupees = double.tryParse(amountText);

    if (amountInRupees == null || amountInRupees <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid income amount.')),
      );
      return;
    }

    final amountInPaise = (amountInRupees * 100).round();

    final income = MonthlyIncomeEntity(
      incomeId:
          existingIncome?.incomeId ??
          'inc_${DateTime.now().microsecondsSinceEpoch}',
      userId: _userId!,
      incomeMonth: DateTime(_selectedMonth.year, _selectedMonth.month),
      amount: amountInPaise,
      source: _sourceController.text.trim().isEmpty
          ? null
          : _sourceController.text.trim(),
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
    );

    _bloc.add(SaveMonthlyIncome(income));
  }

  @override
  void dispose() {
    _bloc.close();
    _amountController.dispose();
    _sourceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String get _monthLabel {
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

    return '${months[_selectedMonth.month - 1]} ${_selectedMonth.year}';
  }

  void _changeMonth(int offset) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + offset,
      );
    });

    _loadIncome();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        appBar: AppBar(title: const Text('Monthly Income'), centerTitle: false),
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
                          style: Theme.of(context).textTheme.titleMedium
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
                      child: BlocListener<MonthlyIncomeBloc, MonthlyIncomeState>(
                        listener: (context, state) {
                          if (state is MonthlyIncomeLoaded) {
                            final income = state.income;

                            _amountController.text = income == null
                                ? ''
                                : (income.amount / 100).toStringAsFixed(2);

                            _sourceController.text = income?.source ?? '';
                            _noteController.text = income?.note ?? '';
                          }
                        },
                        child: BlocBuilder<MonthlyIncomeBloc, MonthlyIncomeState>(
                          builder: (context, state) {
                            if (state is MonthlyIncomeLoading ||
                                state is MonthlyIncomeInitial) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            if (state is MonthlyIncomeError) {
                              return Center(child: Text(state.message));
                            }

                            if (state is MonthlyIncomeLoaded) {
                              final income = state.income;

                              return SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (income != null) ...[
                                      Card(
                                        child: ListTile(
                                          title: const Text(
                                            'Recorded monthly income',
                                          ),
                                          subtitle: Text(
                                            '₹${(income.amount / 100).toStringAsFixed(2)}',
                                          ),
                                          trailing: IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline,
                                            ),
                                            onPressed: () async {
                                              final shouldDelete = await showDialog<bool>(
                                                context: context,
                                                builder: (dialogContext) =>
                                                    AlertDialog(
                                                      title: const Text(
                                                        'Delete monthly income?',
                                                      ),
                                                      content: const Text(
                                                        'Are you sure you want to delete the income recorded for this month?',
                                                      ),
                                                      actions: [
                                                        TextButton(
                                                          onPressed: () =>
                                                              Navigator.pop(
                                                                dialogContext,
                                                                false,
                                                              ),
                                                          child: const Text(
                                                            'Cancel',
                                                          ),
                                                        ),
                                                        FilledButton(
                                                          onPressed: () =>
                                                              Navigator.pop(
                                                                dialogContext,
                                                                true,
                                                              ),
                                                          child: const Text(
                                                            'Delete',
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                              );

                                              if (shouldDelete == true &&
                                                  mounted) {
                                                _bloc.add(
                                                  DeleteMonthlyIncome(
                                                    userId: _userId!,
                                                    month: _selectedMonth,
                                                  ),
                                                );
                                              }
                                            },
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                    ],
                                    _buildIncomeForm(income),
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

  Widget _buildIncomeForm(MonthlyIncomeEntity? income) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          income == null ? 'Add monthly income' : 'Update monthly income',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          decoration: const InputDecoration(
            labelText: 'Monthly income',
            prefixText: '₹ ',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _sourceController,
          decoration: const InputDecoration(
            labelText: 'Income source (optional)',
            hintText: 'e.g. Salary, Freelancing',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _noteController,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Note (optional)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => _saveIncome(income),
            child: Text(income == null ? 'Save Income' : 'Update Income'),
          ),
        ),
      ],
    );
  }
}
