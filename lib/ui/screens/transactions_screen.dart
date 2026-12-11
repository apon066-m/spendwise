import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../domain/category.dart';
import '../../domain/expense.dart';
import '../../providers/expense_provider.dart';
import '../widgets/expense_tile.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  ExpenseCategory? _selected; // null means "All"

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Expense> _applyFilters(List<Expense> all) {
    final q = _query.trim().toLowerCase();
    return all.where((e) {
      final matchesCategory = _selected == null || e.category == _selected;
      final matchesText = q.isEmpty ||
          e.title.toLowerCase().contains(q) ||
          e.note.toLowerCase().contains(q);
      return matchesCategory && matchesText;
    }).toList();
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _query = '';
      _selected = null;
    });
  }

  void _deleteWithUndo(Expense expense) {
    final provider = context.read<ExpenseProvider>();
    final messenger = ScaffoldMessenger.of(context);

    provider.deleteExpense(expense.id);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${expense.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => provider.restoreExpense(expense),
          ),
        ),
      );
  }

  void _showDetails(Expense expense) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: expense.category.color,
                    child: Icon(expense.category.icon, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(expense.title,
                        style: theme.textTheme.titleLarge),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(formatMoney(expense.amount),
                  style: theme.textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text('Category: ${expense.category.label}',
                  style: theme.textTheme.bodyLarge),
              Text('Date: ${formatDateLong(expense.date)}',
                  style: theme.textTheme.bodyLarge),
              Text(
                expense.note.isEmpty
                    ? 'Note: none'
                    : 'Note: ${expense.note}',
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close),
                      label: const Text('Close'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.error,
                        foregroundColor: theme.colorScheme.onError,
                      ),
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _deleteWithUndo(expense);
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final all = context.watch<ExpenseProvider>().expenses;
    final results = _applyFilters(all);
    final filtersActive = _query.trim().isNotEmpty || _selected != null;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        // Keeps the list readable on tablets and wide windows
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  labelText: 'Search expenses',
                  hintText: 'Title or note',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() {
                      _searchController.clear();
                      _query = '';
                    }),
                  ),
                ),
              ),
            ),
            // Category filter chips (horizontal scroll on small screens)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _selected == null,
                    onSelected: (_) => setState(() => _selected = null),
                  ),
                  for (final c in ExpenseCategory.values) ...[
                    const SizedBox(width: 8),
                    ChoiceChip(
                      avatar: Icon(c.icon, size: 18),
                      label: Text(c.label),
                      selected: _selected == c,
                      onSelected: (_) => setState(
                              () => _selected = _selected == c ? null : c),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                // liveRegion: screen readers announce when the count changes
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    '${results.length} '
                        '${results.length == 1 ? 'expense' : 'expenses'}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? _EmptyState(
                hasData: all.isNotEmpty,
                filtersActive: filtersActive,
                onClear: _clearFilters,
              )
                  : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                itemCount: results.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final expense = results[i];
                  return Dismissible(
                    key: ValueKey(expense.id),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => _deleteWithUndo(expense),
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 24),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(Icons.delete,
                          color: theme.colorScheme.onError),
                    ),
                    child: ExpenseTile(
                      expense: expense,
                      onTap: () => _showDetails(expense),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasData;
  final bool filtersActive;
  final VoidCallback onClear;

  const _EmptyState({
    required this.hasData,
    required this.filtersActive,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final noMatches = hasData && filtersActive;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              noMatches ? Icons.search_off : Icons.receipt_long_outlined,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              noMatches ? 'No matching expenses' : 'No expenses yet',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              noMatches
                  ? 'Try a different word or category.'
                  : 'Tap "Add expense" to log your first one.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            if (noMatches) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onClear,
                child: const Text('Clear filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}