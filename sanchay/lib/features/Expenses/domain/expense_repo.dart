// abstract class ExpenseRepository() {
//   Future<Category?> getCategoryById(String categoryId);

//   Future<void> saveExpense(Expense expense);
// }


// class DriftExpenseRepository implements ExpenseRepository {
//   final AppDatabase db;

//   DriftExpenseRepository(this.db);

//   @override
//   Future<Category?> getCategoryById(String categoryId) {
//     final category = db.getCategoryById(categoryId);
//     return Future.value(category);
//   }

//   @override
//   Future<void> saveExpense(Expense expense) async {
//     try {
//       await db.insertExpense(expense);
//       return Future.value();
//     } catch (e) {
//       throw ExpensePersistenceException('Failed to save expense: ${e.toString()}');
//     }
//   }
// }

// class SaveExpenseUseCase {
//   final ExpenseRepository expenseRepository;

//   SaveExpenseUseCase(this.expenseRepository);

//   Future<void> execute(Expense expense) async {
//     if(expense.amountInPaise <= 0) {
//       throw InvalidExpenseAmountException('Expense amount must be greater than zero.');
//     }
    
//     final category = await expenseRepository.getCategoryById(expense.categoryId);
//     if(category == null) {
//       throw InvalidCategoryException('Category not found for the given categoryId.');
//     }

//     await expenseRepository.saveExpense(expense);
//   }
// }

// class ExpenseBloc extends Bloc<ExpenseEvent, ExpenseState> {
//   final SaveExpenseUseCase saveExpenseUseCase;

//   ExpenseBloc(this.saveExpenseUseCase)
//       : super(ExpenseInitial()) {

//     on<SaveExpenseEvent>((event, emit) async {
//       emit(ExpenseLoading());
//       try {
//         await saveExpenseUseCase.execute(event.expense);
//         emit(ExpenseSuccess());
//       } on InvalidExpenseAmountException {
//         emit(ExpenseFailure('Expense amount must be greater than zero.'));
//       } on InvalidCategoryException {
//         emit(ExpenseFailure('Category not found for the given categoryId.'));
//       } on ExpensePersistenceException {
//         emit(ExpenseFailure('Failed to save expense.'));
//       } catch (e) {
//         emit(ExpenseFailure(e.toString()));
//       }
//     });
//   }
// }


import 'entities/expense_entity.dart';

abstract interface class ExpenseRepository {
  Future<void> addExpense(ExpenseEntity expense);

  Future<List<ExpenseEntity>> getExpenses();

  Future<void> updateExpense(ExpenseEntity expense);

  Future<void> deleteExpense(String expenseId);

  Future<List<ExpenseEntity>> getExpensesForDateRange({
  required String userId,
  required DateTime startDate,
  required DateTime endDate,
});
}
