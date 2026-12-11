import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/service_locator.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/expense_entity.dart';
import '../../domain/usecases/get_categories_usecase.dart';
import '../bloc/expense_bloc.dart';
import '../bloc/expense_event.dart';
import '../bloc/expense_state.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_paths.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ExpenseBloc>()..add(const LoadExpenses()),
      child: const _TransactionsView(),
    );
  }
}

class _TransactionsView extends StatefulWidget {
  const _TransactionsView();

  @override
  State<_TransactionsView> createState() => _TransactionsViewState();
}

class _TransactionsViewState extends State<_TransactionsView> {
  final TextEditingController _searchController = TextEditingController();

  late final Future<List<CategoryEntity>> _categoriesFuture;

  DateTime _selectedMonth = DateTime.now();
  String _searchQuery = '';
  String? _selectedCategoryId;
  String? _selectedPaymentMethod;
  DateTimeRange? _selectedDateRange;

  final List<String> _paymentMethods = [
    'Cash',
    'UPI',
    'Debit Card',
    'Credit Card',
    'Bank Transfer',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _categoriesFuture = getIt<GetCategoriesUseCase>()();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _changeMonth(int difference) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + difference,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transactions'), centerTitle: false),
      body: FutureBuilder<List<CategoryEntity>>(
        future: _categoriesFuture,
        builder: (context, categorySnapshot) {
          if (categorySnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (categorySnapshot.hasError || !categorySnapshot.hasData) {
            return const Center(child: Text('Unable to load categories.'));
          }

          final categories = categorySnapshot.data!;

          return BlocBuilder<ExpenseBloc, ExpenseState>(
            builder: (context, state) {
              if (state is ExpenseLoading || state is ExpenseInitial) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is ExpenseError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.message),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () {
                          context.read<ExpenseBloc>().add(const LoadExpenses());
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              if (state is ExpenseLoaded) {
                return _buildTransactions(context, state.expenses, categories);
              }

              return const SizedBox.shrink();
            },
          );
        },
      ),
    );
  }

  Widget _buildTransactions(
    BuildContext context,
    List<ExpenseEntity> expenses,
    List<CategoryEntity> categories,
  ) {
    final categoryById = {
      for (final category in categories) category.categoryId: category,
    };

    final monthlyExpenses = expenses.where((expense) {
      return expense.expenseDate.year == _selectedMonth.year &&
          expense.expenseDate.month == _selectedMonth.month;
    }).toList()..sort((a, b) => b.expenseDate.compareTo(a.expenseDate));

    final filteredExpenses = monthlyExpenses.where((expense) {
      // Search filter
      final categoryName = categoryById[expense.categoryId]?.name ?? '';

      final searchableText = [
        categoryName,
        expense.paymentMethod ?? '',
        expense.note ?? '',
        expense.description ?? '',
      ].join(' ').toLowerCase();

      if (!searchableText.contains(_searchQuery.toLowerCase())) {
        return false;
      }

      // Category filter
      if (_selectedCategoryId != null &&
          expense.categoryId != _selectedCategoryId) {
        return false;
      }

      // Payment method filter
      if (_selectedPaymentMethod != null &&
          expense.paymentMethod != _selectedPaymentMethod) {
        return false;
      }

      // Date range filter (inclusive)
      if (_selectedDateRange != null) {
        final expenseDate = DateTime(
          expense.expenseDate.year,
          expense.expenseDate.month,
          expense.expenseDate.day,
        );

        final startDate = DateTime(
          _selectedDateRange!.start.year,
          _selectedDateRange!.start.month,
          _selectedDateRange!.start.day,
        );

        final endDate = DateTime(
          _selectedDateRange!.end.year,
          _selectedDateRange!.end.month,
          _selectedDateRange!.end.day,
        );

        if (expenseDate.isBefore(startDate) || expenseDate.isAfter(endDate)) {
          return false;
        }
      }

      return true;
    }).toList();

    final monthlyTotal = monthlyExpenses.fold<int>(
      0,
      (total, expense) => total + expense.amount,
    );

    final groupedExpenses = <DateTime, List<ExpenseEntity>>{};

    for (final expense in filteredExpenses) {
      final date = DateTime(
        expense.expenseDate.year,
        expense.expenseDate.month,
        expense.expenseDate.day,
      );

      groupedExpenses.putIfAbsent(date, () => []).add(expense);
    }

    final groupedDates = groupedExpenses.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return Column(
      children: [
        _buildMonthSelector(),
        _buildMonthlyTotal(monthlyTotal),
        _buildSearchField(),
        _buildFilterControls(categories),
        Expanded(
          child: filteredExpenses.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: groupedDates.length,
                  itemBuilder: (context, index) {
                    final date = groupedDates[index];
                    final dateExpenses = groupedExpenses[date]!;

                    return _buildDateGroup(date, dateExpenses, categoryById);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildMonthSelector() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => _changeMonth(-1),
            icon: const Icon(Icons.chevron_left),
          ),
          Text(
            _monthName(_selectedMonth),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          IconButton(
            onPressed: () => _changeMonth(1),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyTotal(int total) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TOTAL SPENDING',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 1,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _formatAmount(total),
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() => _searchQuery = value.trim());
        },
        decoration: InputDecoration(
          hintText: 'Search transactions',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                  icon: const Icon(Icons.close),
                )
              : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildFilterControls(List<CategoryEntity> categories) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          // Category filter
          PopupMenuButton<String?>(
            onSelected: (value) {
              setState(() => _selectedCategoryId = value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String?>(
                value: null,
                child: Text('All categories'),
              ),
              ...categories.map(
                (category) => PopupMenuItem<String?>(
                  value: category.categoryId,
                  child: Text(category.name),
                ),
              ),
            ],
            child: Chip(
              label: Text(
                _selectedCategoryId == null
                    ? 'Category'
                    : categories
                          .firstWhere(
                            (c) => c.categoryId == _selectedCategoryId,
                          )
                          .name,
              ),
              avatar: const Icon(Icons.category_outlined, size: 18),
            ),
          ),

          // Payment method filter
          PopupMenuButton<String?>(
            onSelected: (value) {
              setState(() => _selectedPaymentMethod = value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String?>(
                value: null,
                child: Text('All payment methods'),
              ),
              ..._paymentMethods.map(
                (method) =>
                    PopupMenuItem<String?>(value: method, child: Text(method)),
              ),
            ],
            child: Chip(
              label: Text(_selectedPaymentMethod ?? 'Payment'),
              avatar: const Icon(Icons.payment_outlined, size: 18),
            ),
          ),

          // Date range filter
          ActionChip(
            avatar: const Icon(Icons.date_range, size: 18),
            label: Text(
              _selectedDateRange == null ? 'Date range' : 'Custom dates',
            ),
            onPressed: () async {
              final range = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
                initialDateRange: _selectedDateRange,
              );

              if (range != null) {
                setState(() => _selectedDateRange = range);
              }
            },
          ),

          if (_selectedCategoryId != null ||
              _selectedPaymentMethod != null ||
              _selectedDateRange != null)
            ActionChip(
              label: const Text('Clear filters'),
              onPressed: () {
                setState(() {
                  _selectedCategoryId = null;
                  _selectedPaymentMethod = null;
                  _selectedDateRange = null;
                });
              },
            ),
        ],
      ),
    );
  }

  Widget _buildDateGroup(
    DateTime date,
    List<ExpenseEntity> expenses,
    Map<String, CategoryEntity> categoryById,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 10),
          child: Text(
            _formatDateHeader(date),
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              for (int i = 0; i < expenses.length; i++) ...[
                _buildExpenseTile(
                  expenses[i],
                  categoryById[expenses[i].categoryId],
                ),
                if (i != expenses.length - 1)
                  const Divider(height: 1, indent: 68),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _editExpense(ExpenseEntity expense) async {
    final updated = await context.push<bool>(
      RoutePaths.addExpense,
      extra: expense,
    );

    if (!mounted) return;

    if (updated == true) {
      context.read<ExpenseBloc>().add(const LoadExpenses());
    }
  }

  Future<void> _confirmDeleteExpense(ExpenseEntity expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete expense?'),
        content: const Text(
          'Are you sure you want to delete this expense? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'Delete',
              style: TextStyle(
                color: Theme.of(dialogContext).colorScheme.error,
              ),
            ),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    context.read<ExpenseBloc>().add(DeleteExpense(expense.expenseId));
  }

  Widget _buildExpenseTile(ExpenseEntity expense, CategoryEntity? category) {
    final colors = Theme.of(context).colorScheme;
    final categoryName = category?.name ?? 'Other';

    return ListTile(
      onTap: () => _editExpense(expense),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      leading: CircleAvatar(
        backgroundColor: colors.primaryContainer,
        child: Icon(_categoryIcon(categoryName), color: colors.primary),
      ),
      title: Text(
        categoryName,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        expense.note?.isNotEmpty == true
            ? expense.note!
            : expense.paymentMethod ?? 'Expense',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '-${_formatAmount(expense.amount)}',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'edit') {
                _editExpense(expense);
              } else if (value == 'delete') {
                _confirmDeleteExpense(expense);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 18),
                    SizedBox(width: 10),
                    Text('Edit'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, size: 18, color: colors.error),
                    const SizedBox(width: 10),
                    Text('Delete', style: TextStyle(color: colors.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            const Text(
              'No transactions found',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Try a different search term.'
                  : 'Your expenses for this month will appear here.',
              textAlign: TextAlign.center,
            ),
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

  String _formatDateHeader(DateTime date) {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));

    if (_isSameDay(date, today)) return 'Today';
    if (_isSameDay(date, yesterday)) return 'Yesterday';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  bool _isSameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  String _formatAmount(int paise) {
    final rupees = (paise / 100).toStringAsFixed(2);
    return '\u{20B9}$rupees';
  }
}
