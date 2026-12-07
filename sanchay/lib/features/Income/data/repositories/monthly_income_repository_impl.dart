import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/monthly_income_entity.dart';
import '../../domain/repositories/monthly_income_repository.dart';

class MonthlyIncomeRepositoryImpl implements MonthlyIncomeRepository {
  final AppDatabase _database;

  MonthlyIncomeRepositoryImpl(this._database);

  @override
  Future<MonthlyIncomeEntity?> getIncomeForMonth(
    String userId,
    DateTime month,
  ) async {
    final monthKey = _formatMonth(month);

    final record = await (_database.select(_database.monthlyIncomes)
          ..where(
            (table) =>
                table.userId.equals(userId) &
                table.incomeMonth.equals(monthKey),
          ))
        .getSingleOrNull();

    if (record == null) return null;
 
    return _toEntity(record);
  }

  @override
  Future<void> saveMonthlyIncome(MonthlyIncomeEntity income) async {
    final monthKey = _formatMonth(income.incomeMonth);

    final existing = await (_database.select(_database.monthlyIncomes)
          ..where(
            (table) =>
                table.userId.equals(income.userId) &
                table.incomeMonth.equals(monthKey),
          ))
        .getSingleOrNull();

    final now = DateTime.now().toUtc().toIso8601String();

    if (existing != null) {
      await (_database.update(_database.monthlyIncomes)
            ..where((table) => table.incomeId.equals(existing.incomeId)))
          .write(
        MonthlyIncomesCompanion(
          amount: Value(income.amount),
          source: Value(income.source),
          note: Value(income.note),
          updatedAt: Value(now),
        ),
      );

      return;
    }

    await _database.into(_database.monthlyIncomes).insert(
          MonthlyIncomesCompanion.insert(
            incomeId: income.incomeId,
            userId: income.userId,
            incomeMonth: monthKey,
            amount: income.amount,
            source: Value(income.source),
            note: Value(income.note),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  @override
  Future<void> deleteMonthlyIncome(
    String userId,
    DateTime month,
  ) async {
    final monthKey = _formatMonth(month);

    await (_database.delete(_database.monthlyIncomes)
          ..where(
            (table) =>
                table.userId.equals(userId) &
                table.incomeMonth.equals(monthKey),
          ))
        .go();
  }

  MonthlyIncomeEntity _toEntity(MonthlyIncome record) {
    return MonthlyIncomeEntity(
      incomeId: record.incomeId,
      userId: record.userId,
      incomeMonth: DateTime.parse('${record.incomeMonth}-01'),
      amount: record.amount,
      source: record.source,
      note: record.note,
    );
  }

  String _formatMonth(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}';
  }
}