import 'package:flutter/material.dart';
import '../../core/formatters.dart';
import '../../domain/category.dart';

class CategoryTile extends StatelessWidget {
  final ExpenseCategory category;
  final double total;

  const CategoryTile({super.key, required this.category, required this.total});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      label: '${category.label}, ${formatMoney(total)} spent',
      excludeSemantics: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              // White icon on a solid dark colour keeps contrast high in both themes
              CircleAvatar(
                radius: 20,
                backgroundColor: category.color,
                child: Icon(category.icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.label,
                      style: theme.textTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      formatMoney(total),
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
