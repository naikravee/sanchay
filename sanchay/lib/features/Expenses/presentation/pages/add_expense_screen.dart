import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../domain/entities/expense_entity.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/usecases/get_categories_usecase.dart';
import '../../../Login/domain/usecases/get_current_user_usecase.dart';
import '../bloc/expense_bloc.dart';
import '../bloc/expense_event.dart';
import '../bloc/expense_state.dart';

class AddExpenseScreen extends StatelessWidget {
  final ExpenseEntity? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ExpenseBloc>(),
      child: _AddExpenseView(expense: expense),
    );
  }
}

class _AddExpenseView extends StatefulWidget {
  final ExpenseEntity? expense;

  const _AddExpenseView({this.expense});

  @override
  State<_AddExpenseView> createState() => _AddExpenseViewState();
}

class _AddExpenseViewState extends State<_AddExpenseView> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  bool get _isEditing => widget.expense != null;

  final List<String> _paymentMethods = [
    'Cash',
    'UPI',
    'Debit Card',
    'Credit Card',
    'Bank Transfer',
    'Other',
  ];

  List<CategoryEntity> _categories = [];
  String? _userId;
  String? _selectedCategoryId;
  String? _selectedPaymentMethod;
  DateTime _selectedDate = DateTime.now();

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final expense = widget.expense;

    if (expense != null) {
      _amountController.text = (expense.amount / 100).toStringAsFixed(2);
      _noteController.text = expense.note ?? '';
      _selectedCategoryId = expense.categoryId;
      _selectedPaymentMethod = expense.paymentMethod;
      _selectedDate = expense.expenseDate;
    }

    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final user = await getIt<GetCurrentUserUseCase>()();
      final categories = await getIt<GetCategoriesUseCase>()();

      if (!mounted) return;

      if (user == null) {
        setState(() => _isLoading = false);
        _showMessage('Unable to find your local user.');
        return;
      }

      setState(() {
        _userId = user.userId;
        _categories = categories;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showMessage('Unable to load expense details.');
    }
  }

  int? _parseAmountToPaise(String value) {
    final input = value.trim();

    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(input)) {
      return null;
    }

    final parts = input.split('.');
    final rupees = int.tryParse(parts[0]);

    if (rupees == null) return null;

    final paise = parts.length == 2 ? int.parse(parts[1].padRight(2, '0')) : 0;

    return (rupees * 100) + paise;
  }

  String _generateExpenseId() {
    final random = Random.secure();
    final id = List.generate(
      16,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();

    return 'exp_$id';
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (date != null && mounted) {
      setState(() => _selectedDate = date);
    }
  }

  void _saveExpense() {
    final amount = _parseAmountToPaise(_amountController.text);

    if (amount == null || amount <= 0) {
      _showMessage('Enter a valid amount.');
      return;
    }

    if (_selectedCategoryId == null) {
      _showMessage('Please select a category.');
      return;
    }

    if (_userId == null) {
      _showMessage('User details are unavailable.');
      return;
    }

    final existingExpense = widget.expense;

    final expense = ExpenseEntity(
      expenseId: existingExpense?.expenseId ?? _generateExpenseId(),
      userId: existingExpense?.userId ?? _userId!,
      categoryId: _selectedCategoryId!,
      expenseDate: _selectedDate,
      amount: amount,
      paymentMethod: _selectedPaymentMethod,
      description: existingExpense?.description,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
    );

    setState(() => _isSaving = true);

    if (_isEditing) {
      context.read<ExpenseBloc>().add(UpdateExpense(expense));
    } else {
      context.read<ExpenseBloc>().add(AddExpense(expense));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return BlocConsumer<ExpenseBloc, ExpenseState>(
      listener: (context, state) {
        if (!_isSaving) return;

        if (state is ExpenseLoaded) {
          context.pop(true);
        } else if (state is ExpenseError) {
          setState(() => _isSaving = false);
          _showMessage(state.message);
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: Text(_isEditing ? 'Edit Expense' : 'Add Expense')),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAmountField(colors),
                        const SizedBox(height: 28),
                        _buildSectionTitle('Category'),
                        const SizedBox(height: 12),
                        _buildCategoryGrid(colors),
                        const SizedBox(height: 28),
                        _buildSectionTitle('Payment Method'),
                        const SizedBox(height: 12),
                        _buildPaymentMethods(colors),
                        const SizedBox(height: 28),
                        _buildSectionTitle('Date'),
                        const SizedBox(height: 12),
                        _buildDateSelector(colors),
                        const SizedBox(height: 28),
                        _buildSectionTitle('Note (Optional)'),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _noteController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            hintText: 'What was this expense for?',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: FilledButton(
                            onPressed: _isSaving ? null : _saveExpense,
                            child: _isSaving
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(_isEditing ? 'Update Expense' : 'Save Expense'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget _buildAmountField(ColorScheme colors) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AMOUNT',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
            decoration: const InputDecoration(
              prefixText: '\u{20B9} ',
              hintText: '0.00',
              border: InputBorder.none,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    );
  }

  Widget _buildCategoryGrid(ColorScheme colors) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.9,
      ),
      itemBuilder: (context, index) {
        final category = _categories[index];
        final isSelected = _selectedCategoryId == category.categoryId;

        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            setState(() {
              _selectedCategoryId = category.categoryId;
            });
          },
          child: Container(
            decoration: BoxDecoration(
              color: isSelected
                  ? colors.primaryContainer
                  : colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? colors.primary : colors.outlineVariant,
                width: isSelected ? 1.5 : 0.7,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _categoryIcon(category.name),
                  color: colors.primary,
                  size: 26,
                ),
                const SizedBox(height: 6),
                Text(
                  category.name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _categoryIcon(String name) {
    switch (name.toLowerCase()) {
      case 'food':
        return Icons.restaurant;
      case 'travel':
        return Icons.directions_car;
      case 'shopping':
        return Icons.shopping_bag;
      case 'bills':
        return Icons.receipt_long;
      case 'entertainment':
        return Icons.movie;
      case 'health':
        return Icons.favorite;
      case 'education':
        return Icons.school;
      default:
        return Icons.category;
    }
  }

  Widget _buildPaymentMethods(ColorScheme colors) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _paymentMethods.map((method) {
        return ChoiceChip(
          label: Text(method),
          selected: _selectedPaymentMethod == method,
          onSelected: (selected) {
            setState(() {
              _selectedPaymentMethod = selected ? method : null;
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildDateSelector(ColorScheme colors) {
    return OutlinedButton.icon(
      onPressed: _selectDate,
      icon: const Icon(Icons.calendar_today_outlined),
      label: Text(
        '${_selectedDate.day.toString().padLeft(2, '0')}/'
        '${_selectedDate.month.toString().padLeft(2, '0')}/'
        '${_selectedDate.year}',
      ),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 48),
        alignment: Alignment.centerLeft,
      ),
    );
  }
}
