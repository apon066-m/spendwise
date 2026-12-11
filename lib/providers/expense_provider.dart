import 'package:flutter/material.dart';
import '../data/dummy_data.dart';
import '../domain/category.dart';
import '../domain/expense.dart';

class ExpenseProvider extends ChangeNotifier {
  final List<Expense> _expenses = buildDummyExpenses();
  double _monthlyBudget = 800;

  double get monthlyBudget => _monthlyBudget;

  // Newest first
  List<Expense> get expenses {
    final list = [..._expenses];
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  // "This month" = last 30 days (keeps dummy data meaningful any day)
  List<Expense> get _recent {
    final cutoff = DateTime.now().subtract(const Duration(days: 30));
    return _expenses.where((e) => e.date.isAfter(cutoff)).toList();
  }

  double get totalSpent => _recent.fold(0.0, (sum, e) => sum + e.amount);

  double get remaining => _monthlyBudget - totalSpent;

  double get progress =>
      _monthlyBudget <= 0 ? 0 : (totalSpent / _monthlyBudget).clamp(0.0, 1.0);

  Map<ExpenseCategory, double> get spendByCategory {
    final map = <ExpenseCategory, double>{};
    for (final e in _recent) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return map;
  }

  void addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
    String note = '',
  }) {
    _expenses.add(Expense(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      amount: amount,
      category: category,
      date: date,
      note: note.trim(),
    ));
    notifyListeners();
  }

  void deleteExpense(String id) {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void restoreExpense(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void setBudget(double value) {
    _monthlyBudget = value;
    notifyListeners();
  }

  // Privacy feature: "Delete my data"
  void clearAll() {
    _expenses.clear();
    notifyListeners();
  }

  void resetDemoData() {
    _expenses
      ..clear()
      ..addAll(buildDummyExpenses());
    notifyListeners();
  }
}