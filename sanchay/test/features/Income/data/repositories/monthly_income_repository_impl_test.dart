import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:sanchay/core/database/app_database.dart';
import 'package:sanchay/features/Income/data/repositories/monthly_income_repository_impl.dart';
import 'package:sanchay/features/Income/domain/entities/monthly_income_entity.dart';

void main() {
  late AppDatabase database;
  late MonthlyIncomeRepositoryImpl repository;

  setUp(() async {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    repository = MonthlyIncomeRepositoryImpl(database);

    await database
        .into(database.users)
        .insert(
          UsersCompanion.insert(
            userId: 'usr_test',
            username: 'Test User',
            createdAt: DateTime.now().toUtc().toIso8601String(),
          ),
        );

    await database
        .into(database.users)
        .insert(
          UsersCompanion.insert(
            userId: 'usr_test_2',
            username: 'Test User 2',
            createdAt: DateTime.now().toUtc().toIso8601String(),
          ),
        );
  });

  tearDown(() async {
    await database.close();
  });

  final income = MonthlyIncomeEntity(
    incomeId: 'inc_test',
    userId: 'usr_test',
    incomeMonth: DateTime(2026, 12),
    amount: 5000000,
    source: 'Salary',
    note: 'December salary',
  );

  // Tests go here.
  group('MonthlyIncomeRepositoryImpl', () {
    test('saves and retrieves monthly income', () async {
      await repository.saveMonthlyIncome(income);

      final result = await repository.getIncomeForMonth(
        'usr_test',
        DateTime(2026, 12),
      );

      expect(result, isNotNull);
      expect(result!.amount, 5000000);
      expect(result.source, 'Salary');
      expect(result.note, 'December salary');
    });

    test('returns null when income does not exist', () async {
      final result = await repository.getIncomeForMonth(
        'usr_test',
        DateTime(2026, 12),
      );

      expect(result, isNull);
    });

    test(
      'updates existing monthly income without creating duplicates',
      () async {
        await repository.saveMonthlyIncome(income);

        final updatedIncome = MonthlyIncomeEntity(
          incomeId: 'inc_another_id',
          userId: 'usr_test',
          incomeMonth: DateTime(2026, 12, 15),
          amount: 6000000,
          source: 'Updated Salary',
          note: 'Revised December salary',
        );

        await repository.saveMonthlyIncome(updatedIncome);

        final result = await repository.getIncomeForMonth(
          'usr_test',
          DateTime(2026, 12),
        );

        final records = await database.select(database.monthlyIncomes).get();

        expect(records.length, 1);
        expect(result!.amount, 6000000);
        expect(result.incomeId, 'inc_test');
        expect(result.source, 'Updated Salary');
      },
    );

    test('keeps different months separate', () async {
      await repository.saveMonthlyIncome(income);

      final januaryIncome = MonthlyIncomeEntity(
        incomeId: 'inc_jan',
        userId: 'usr_test',
        incomeMonth: DateTime(2027, 1),
        amount: 7000000,
      );

      await repository.saveMonthlyIncome(januaryIncome);

      final records = await database.select(database.monthlyIncomes).get();

      expect(records.length, 2);
    });

    test('keeps different users income separate', () async {
      await repository.saveMonthlyIncome(income);

      final secondUserIncome = MonthlyIncomeEntity(
        incomeId: 'inc_user_2',
        userId: 'usr_test_2',
        incomeMonth: DateTime(2026, 12),
        amount: 8000000,
      );

      await repository.saveMonthlyIncome(secondUserIncome);

      final firstUserResult = await repository.getIncomeForMonth(
        'usr_test',
        DateTime(2026, 12),
      );

      final secondUserResult = await repository.getIncomeForMonth(
        'usr_test_2',
        DateTime(2026, 12),
      );

      expect(firstUserResult!.amount, 5000000);
      expect(secondUserResult!.amount, 8000000);
    });

    test('deletes monthly income', () async {
      await repository.saveMonthlyIncome(income);

      await repository.deleteMonthlyIncome('usr_test', DateTime(2026, 12));

      final result = await repository.getIncomeForMonth(
        'usr_test',
        DateTime(2026, 12),
      );

      expect(result, isNull);
    });
  });
}
