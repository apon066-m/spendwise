import '../domain/category.dart';
import '../domain/expense.dart';

// In a full app, this file would be replaced by a repository that calls
// a REST API (GET /expenses) or reads a local database.
List<Expense> buildDummyExpenses() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  DateTime daysAgo(int d) => today.subtract(Duration(days: d));

  return [
    Expense(id: '1', title: 'Campus lunch', amount: 12.50, category: ExpenseCategory.food, date: daysAgo(0), note: 'Chicken wrap'),
    Expense(id: '2', title: 'Bus top-up', amount: 20.00, category: ExpenseCategory.transport, date: daysAgo(1)),
    Expense(id: '3', title: 'Textbook', amount: 64.90, category: ExpenseCategory.study, date: daysAgo(2), note: 'Second-hand'),
    Expense(id: '4', title: 'Movie night', amount: 18.00, category: ExpenseCategory.fun, date: daysAgo(3)),
    Expense(id: '5', title: 'Phone plan', amount: 29.00, category: ExpenseCategory.bills, date: daysAgo(5)),
    Expense(id: '6', title: 'Groceries', amount: 54.30, category: ExpenseCategory.food, date: daysAgo(6), note: 'Weekly shop'),
    Expense(id: '7', title: 'Coffee', amount: 4.80, category: ExpenseCategory.food, date: daysAgo(7)),
    Expense(id: '8', title: 'Printing', amount: 6.20, category: ExpenseCategory.study, date: daysAgo(9)),
    Expense(id: '9', title: 'Train ticket', amount: 15.40, category: ExpenseCategory.transport, date: daysAgo(11)),
    Expense(id: '10', title: 'Streaming', amount: 12.99, category: ExpenseCategory.bills, date: daysAgo(14)),
  ];
}