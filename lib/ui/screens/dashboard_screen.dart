import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/category.dart';
import '../../providers/expense_provider.dart';
import '../widgets/category_tile.dart';
import '../widgets/expense_tile.dart';
import '../widgets/summary_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<ExpenseProvider>();

    final summary = SummaryCard(
      spent: data.totalSpent,
      budget: data.monthlyBudget,
      remaining: data.remaining,
      progress: data.progress,
    );
    final categories = _CategorySection(spend: data.spendByCategory);
    final recent = _RecentSection(
      expenses: data.expenses.take(3).toList(),
    );

    // LayoutBuilder: choose a layout from the space we are given
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 700;

        if (wide) {
          // Tablet / landscape / browser: two columns
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          summary,
                          const SizedBox(height: 24),
                          categories,
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(child: recent),
                  ],
                ),
              ),
            ),
          );
        }

        // Phone portrait: single column
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            summary,
            const SizedBox(height: 24),
            categories,
            const SizedBox(height: 24),
            recent,
          ],
        );
      },
    );
  }
}

class _CategorySection extends StatelessWidget {
  final Map<ExpenseCategory, double> spend;

  const _CategorySection({required this.spend});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = spend.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text('Spending by category',
              style: theme.textTheme.titleMedium),
        ),
        const SizedBox(height: 12),
        if (entries.isEmpty)
          const Text('No spending yet. Tap "Add expense" to log your first one.')
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: entries.length,
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              // Tile height grows with the user's text size so nothing overflows
              mainAxisExtent: MediaQuery.textScalerOf(context).scale(76),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, i) => CategoryTile(
              category: entries[i].key,
              total: entries[i].value,
            ),
          ),
      ],
    );
  }
}

class _RecentSection extends StatelessWidget {
  final List expenses;

  const _RecentSection({required this.expenses});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text('Recent expenses', style: theme.textTheme.titleMedium),
        ),
        const SizedBox(height: 12),
        if (expenses.isEmpty)
          const Text('Nothing here yet.')
        else
          for (final e in expenses)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ExpenseTile(expense: e),
            ),
      ],
    );
  }
}