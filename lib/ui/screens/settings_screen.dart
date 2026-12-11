import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/validators.dart';
import '../../providers/expense_provider.dart';
import '../../providers/settings_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _budgetController;

  @override
  void initState() {
    super.initState();
    final budget = context.read<ExpenseProvider>().monthlyBudget;
    _budgetController = TextEditingController(text: budget.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  void _saveBudget() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final value = double.parse(_budgetController.text.trim());
    context.read<ExpenseProvider>().setBudget(value);

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text('Budget set to ${formatMoney(value)}')),
      );
  }

  // Adaptive dialog: Material on Android, Cupertino style on iOS
  Future<void> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
    required VoidCallback onConfirm,
  }) async {
    final ok = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    if (ok == true) onConfirm();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<SettingsProvider>();
    final isDark = theme.brightness == Brightness.dark;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ---------- Budget ----------
            _SectionHeader('Monthly budget'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _budgetController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _saveBudget(),
                        decoration: const InputDecoration(
                          labelText: 'Budget for 30 days',
                          prefixText: '\$ ',
                        ),
                        validator: Validators.validateBudget,
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _saveBudget,
                        child: const Text('Save budget'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ---------- Appearance and accessibility ----------
            _SectionHeader('Appearance and accessibility'),
            Card(
              child: Column(
                children: [
                  SwitchListTile.adaptive(
                    title: const Text('Dark mode'),
                    subtitle: const Text('Easier on the eyes in low light'),
                    secondary: const Icon(Icons.dark_mode_outlined),
                    value: isDark,
                    onChanged: settings.setDark,
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.text_fields),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text('Text size',
                                  style: theme.textTheme.bodyLarge),
                            ),
                            Text('${(settings.textScale * 100).round()}%',
                                style: theme.textTheme.titleMedium),
                          ],
                        ),
                        Semantics(
                          label: 'Text size',
                          value: '${(settings.textScale * 100).round()} percent',
                          child: Slider.adaptive(
                            min: 0.85,
                            max: 1.5,
                            divisions: 13,
                            value: settings.textScale,
                            label: '${(settings.textScale * 100).round()}%',
                            onChanged: settings.setTextScale,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ---------- Privacy and data ----------
            _SectionHeader('Privacy and data'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'SpendWise only uses the amount, category, date and an '
                          'optional note. It never asks for bank details, '
                          'location or your real name. In this demo, all data '
                          'is fictional and stays on this device.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.restore),
                      label: const Text('Reset demo data'),
                      onPressed: () => _confirm(
                        title: 'Reset demo data?',
                        message:
                        'This restores the sample expenses and removes '
                            'anything you added.',
                        confirmLabel: 'Reset',
                        onConfirm: () {
                          context.read<ExpenseProvider>().resetDemoData();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Demo data restored')),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                        side: BorderSide(color: theme.colorScheme.error),
                      ),
                      icon: const Icon(Icons.delete_forever_outlined),
                      label: const Text('Delete all my data'),
                      onPressed: () => _confirm(
                        title: 'Delete all data?',
                        message:
                        'Every expense will be removed. This cannot be '
                            'undone.',
                        confirmLabel: 'Delete',
                        onConfirm: () {
                          context.read<ExpenseProvider>().clearAll();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('All data deleted')),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ---------- About ----------
            _SectionHeader('About'),
            Card(
              child: Column(
                children: [
                  const ListTile(
                    leading: Icon(Icons.info_outline),
                    title: Text('SpendWise'),
                    subtitle: Text('Version 1.0 (UI/UX prototype)'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.school_outlined),
                    title: const Text('ICT205 Assessment 2'),
                    subtitle: const Text(
                        'A front-end prototype with no backend. All names, '
                            'amounts and dates are fictional.'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Semantics(
        header: true,
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}