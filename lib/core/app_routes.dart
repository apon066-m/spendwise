import 'package:flutter/material.dart';
import '../ui/screens/add_expense_screen.dart';
import '../ui/screens/main_shell.dart';
import '../ui/screens/welcome_screen.dart';

class AppRoutes {
  static const String welcome = '/';
  static const String home = '/home';
  static const String addExpense = '/add';

  static Map<String, WidgetBuilder> get routes => {
    welcome: (context) => const WelcomeScreen(),
    home: (context) => const MainShell(),
    addExpense: (context) => const AddExpenseScreen(),
  };
}
