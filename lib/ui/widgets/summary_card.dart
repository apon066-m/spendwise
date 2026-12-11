import 'package:flutter/material.dart';
import '../../core/formatters.dart';

class SummaryCard extends StatelessWidget {
  final double spent;
  final double budget;
  final double remaining;
  final double progress;

  const SummaryCard({
    super.key,
    required this.spent,
    required this.budget,
    required this.remaining,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final over = remaining < 0;

    // Colours come from the theme so contrast stays correct in light and dark mode
    final bg = over ? scheme.error : scheme.primary;
    final fg = over ? scheme.onError : scheme.onPrimary;

    final statusText = over
        ? 'Over budget by ${formatMoney(-remaining)}'
        : '${formatMoney(remaining)} left';

    return Semantics(
      // One clear sentence for screen readers instead of many fragments
      label: 'Budget summary. Spent ${formatMoney(spent)} of '
          '${formatMoney(budget)} in the last 30 days. $statusText.',
      excludeSemantics: true,
      child: Card(
        color: bg,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Spent in the last 30 days',
                style: theme.textTheme.bodyMedium?.copyWith(color: fg),
              ),
              const SizedBox(height: 4),
              Text(
                formatMoney(spent),
                style: theme.textTheme.headlineMedium?.copyWith(color: fg),
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                color: fg,
                backgroundColor: fg.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text(
                    statusText,
                    style: theme.textTheme.titleMedium?.copyWith(color: fg),
                  ),
                  Text(
                    'Budget ${formatMoney(budget)}',
                    style: theme.textTheme.bodyMedium?.copyWith(color: fg),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
