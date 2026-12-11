class Validators {
  static String? validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter an amount';
    }
    final number = double.tryParse(value.trim());
    if (number == null) {
      return 'Use numbers only, for example 12.50';
    }
    if (number <= 0) {
      return 'Amount must be greater than \$0';
    }
    if (number > 100000) {
      return 'That amount looks too large. Please check it';
    }
    return null;
  }

  static String? validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a short title';
    }
    if (value.trim().length > 40) {
      return 'Title must be 40 characters or fewer';
    }
    return null;
  }

  static String? validateNote(String? value) {
    if (value != null && value.trim().length > 100) {
      return 'Note must be 100 characters or fewer';
    }
    return null;
  }

  static String? validateBudget(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a monthly budget';
    }
    final number = double.tryParse(value.trim());
    if (number == null) {
      return 'Use numbers only, for example 800';
    }
    if (number < 1 || number > 100000) {
      return 'Budget must be between \$1 and \$100,000';
    }
    return null;
  }
}