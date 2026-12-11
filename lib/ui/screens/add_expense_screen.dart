import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/validators.dart';
import '../../domain/category.dart';
import '../../providers/expense_provider.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  final _dateController = TextEditingController();

  ExpenseCategory? _category;
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    _dateController.text = formatDateLong(_date);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _noteController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 1, now.month, now.day),
      lastDate: now, // no future dates
      helpText: 'Select expense date',
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _dateController.text = formatDateLong(picked);
      });
    }
  }

  void _save() {
    // validate() runs every field's validator and shows the error messages
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final title = _titleController.text.trim();

    context.read<ExpenseProvider>().addExpense(
      title: title,
      amount: double.parse(_amountController.text.trim()),
      category: _category!,
      date: _date,
      note: _noteController.text,
    );

    Navigator.pop(context);
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text('Added "$title"')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Add Expense')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                // Errors appear after the user has interacted with a field
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _amountController,
                      autofocus: true,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        // Digits with an optional decimal point and max 2 decimals
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,2}')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Amount',
                        prefixText: '\$ ',
                        hintText: '12.50',
                      ),
                      validator: Validators.validateAmount,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _titleController,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.sentences,
                      maxLength: 40,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        hintText: 'e.g. Campus lunch',
                      ),
                      validator: Validators.validateTitle,
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<ExpenseCategory>(
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      hint: const Text('Choose a category'),
                      items: [
                        for (final c in ExpenseCategory.values)
                          DropdownMenuItem(
                            value: c,
                            child: Row(
                              children: [
                                Icon(c.icon, color: c.color),
                                const SizedBox(width: 12),
                                Text(c.label),
                              ],
                            ),
                          ),
                      ],
                      onChanged: (value) => setState(() => _category = value),
                      validator: (value) =>
                      value == null ? 'Please choose a category' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _dateController,
                      readOnly: true,
                      onTap: _pickDate,
                      decoration: InputDecoration(
                        labelText: 'Date',
                        suffixIcon: IconButton(
                          tooltip: 'Pick a date',
                          icon: const Icon(Icons.calendar_today),
                          onPressed: _pickDate,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _noteController,
                      textInputAction: TextInputAction.done,
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: 2,
                      maxLength: 100,
                      decoration: const InputDecoration(
                        labelText: 'Note (optional)',
                        // Privacy nudge: discourage sensitive details
                        helperText:
                        'Please don\'t include personal or account details.',
                      ),
                      validator: Validators.validateNote,
                    ),
                    const SizedBox(height: 24),
                    // Primary action
                    FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.check),
                      label: const Text('Save expense'),
                    ),
                    const SizedBox(height: 12),
                    // Secondary action
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Your entry stays on this device in this demo.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}