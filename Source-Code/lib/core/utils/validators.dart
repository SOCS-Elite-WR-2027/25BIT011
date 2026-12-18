class Validators {
  Validators._();

  static String? requiredText(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required.';
    }
    return null;
  }

  static String? nonNegativeNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter a number.';
    }
    final parsed = double.tryParse(value);
    if (parsed == null || parsed < 0) {
      return 'Enter a valid non-negative number.';
    }
    return null;
  }
}
