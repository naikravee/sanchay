
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';

import 'package:sanchay/core/database/app_database.dart';
import 'package:sanchay/features/Expenses/data/repositories/expense_repository_impl.dart';
import 'package:sanchay/features/Expenses/domain/entities/expense_entity.dart';

void main() {
  late AppDatabase database;
  late ExpenseRepositoryImpl repository;

  setUp(() async {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    repository = ExpenseRepositoryImpl(database);

    // Required because expenses have foreign keys.
    await database.into(database.users).insert(
      UsersCompanion.insert(
        userId: 'usr_test',
        username: 'Test User',
        createdAt: '2026-12-06T10:00:00Z',
      ),
    );

    await database.into(database.categories).insert(
      CategoriesCompanion.insert(
        categoryId: 'cat_food',
        name: 'Food',
        isSystem: const Value(true),
        createdAt: '2026-12-06T10:00:00Z',
        updatedAt: '2026-12-06T10:00:00Z',
      ),
    );
  });

  tearDown(() async {
    await database.close();
  });

  ExpenseEntity createExpense({
    String id = 'exp_001',
    int amount = 25000,
    String? note = 'Lunch',
  }) {
    return ExpenseEntity(
      expenseId: id,
      userId: 'usr_test',
      categoryId: 'cat_food',
      expenseDate: DateTime(2026, 12, 6),
      amount: amount,
      paymentMethod: 'UPI',
      description: 'Food expense',
      note: note,
    );
  }

  test('adds and retrieves an expense', () async {
    await repository.addExpense(createExpense());

    final result = await repository.getExpenses();

    expect(result.length, 1);
    expect(result.first.expenseId, 'exp_001');
    expect(result.first.amount, 25000);
    expect(result.first.paymentMethod, 'UPI');
    expect(result.first.note, 'Lunch');
  });

  test('updates an existing expense', () async {
    await repository.addExpense(createExpense());

    await repository.updateExpense(
      createExpense(
        amount: 35000,
        note: 'Dinner',
      ),
    );

    final result = await repository.getExpenses();

    expect(result.first.amount, 35000);
    expect(result.first.note, 'Dinner');
  });

  test('soft deletes an expense', () async {
    await repository.addExpense(createExpense());

    await repository.deleteExpense('exp_001');

    final result = await repository.getExpenses();

    expect(result, isEmpty);

    final storedExpense = await (database.select(database.expenses)
          ..where((table) =>
              table.expenseId.equals('exp_001')))
        .getSingle();

    expect(storedExpense.deletedAt, isNotNull);
  });

  test('does not return soft-deleted expenses', () async {
    await repository.addExpense(createExpense());

    await repository.deleteExpense('exp_001');

    final result = await repository.getExpenses();

    expect(result, isEmpty);
  });

  test('throws when updating a non-existent expense', () async {
    await expectLater(
      repository.updateExpense(createExpense()),
      throwsA(isA<StateError>()),
    );
  });

  test('throws when deleting a non-existent expense', () async {
    await expectLater(
      repository.deleteExpense('exp_missing'),
      throwsA(isA<StateError>()),
    );
  });
}
