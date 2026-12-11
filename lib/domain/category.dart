import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', Icons.restaurant, Color(0xFF9A3412)),
  transport('Transport', Icons.directions_bus, Color(0xFF1D4ED8)),
  study('Study', Icons.menu_book, Color(0xFF6D28D9)),
  fun('Fun', Icons.movie, Color(0xFFBE185D)),
  bills('Bills', Icons.receipt_long, Color(0xFF047857)),
  other('Other', Icons.category, Color(0xFF4B5563));

  final String label;
  final IconData icon;
  final Color color;

  const ExpenseCategory(this.label, this.icon, this.color);
}