import 'package:flutter/material.dart';
import '../../core/app_routes.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _agreed = false;

  void _showPrivacyInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('How SpendWise handles data'),
        content: const Text(
          'This is a demo prototype.\n\n'
              '• We never ask for bank logins, card numbers or your real name.\n'
              '• Only the amount, category, date and an optional note are used.\n'
              '• All data shown is fictional and stays on this device.\n'
              '• You can delete everything at any time in Settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              // Keeps the layout readable on tablets and wide windows
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    label: 'SpendWise logo',
                    child: CircleAvatar(
                      radius: 48,
                      backgroundColor: scheme.primaryContainer,
                      child: Icon(
                        Icons.account_balance_wallet,
                        size: 48,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'SpendWise',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Track your student spending in seconds.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 32),
                  Card(
                    color: scheme.surfaceContainerHighest,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Your privacy comes first',
                              style: theme.textTheme.titleMedium),
                          const SizedBox(height: 8),
                          Text(
                            'No bank login. No real names. Only the amount, '
                                'category and date of your spending.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _agreed,
                    onChanged: (value) =>
                        setState(() => _agreed = value ?? false),
                    title: const Text(
                      'I understand this is a demo and no real data is stored.',
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Primary action: disabled until consent is given
                  FilledButton(
                    onPressed: _agreed
                        ? () => Navigator.pushReplacementNamed(
                        context, AppRoutes.home)
                        : null,
                    child: const Text('Get Started'),
                  ),
                  const SizedBox(height: 8),
                  // Secondary action
                  OutlinedButton(
                    onPressed: _showPrivacyInfo,
                    child: const Text('Learn more about privacy'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
