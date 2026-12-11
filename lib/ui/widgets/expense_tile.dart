import 'package:flutter/material.dart';
import '../../core/formatters.dart';
import '../../domain/expense.dart';

class ExpenseTile extends StatelessWidget {
  final Expense expense;
  final VoidCallback? onTap;

  const ExpenseTile({super.key, required this.expense, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      label: '${expense.title}, ${expense.category.label}, '
          '${formatMoney(expense.amount)}, ${formatDate(expense.date)}',
      button: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: Card(
        clipBehavior: Clip.antiAlias, // keeps the tap ripple inside the rounded corners
        child: ListTile(
          onTap: onTap,
          leading: CircleAvatar(
            backgroundColor: expense.category.color,
            child: Icon(expense.category.icon, color: Colors.white),
          ),
          title: Text(
            expense.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${expense.category.label} • ${formatDate(expense.date)}',
          ),
          trailing: Text(
            formatMoney(expense.amount),
            style: theme.textTheme.titleMedium,
          ),
        ),
      ),
    );
  }
}
