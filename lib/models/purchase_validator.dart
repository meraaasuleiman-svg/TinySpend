class PurchaseValidator {
  const PurchaseValidator();

  static const categories = ['Food', 'Transport', 'Other'];
  static const requiredFieldsError = 'Enter name, amount and category.';
  static const amountError = 'Enter a positive amount with up to 2 decimals.';

  int? parseAmount(String input) {
    List<String> parts = input.trim().split('.');
    if (parts.length > 2) return null;

    String riyals = parts.first;
    String dirhams = parts.length == 2 ? parts[1] : '';
    if (dirhams.length > 2) return null;

    String digits = riyals + dirhams;
    if (digits.isEmpty) return null;
    for (int i = 0; i < digits.length; i++) {
      int digit = digits.codeUnitAt(i);
      if (digit < 48 || digit > 57) return null; // Codes for '0' through '9'.
    }

    // Join the digits before parsing so we stay within SQLite's integer range.
    if (riyals.isEmpty) riyals = '0';
    return int.tryParse('$riyals${dirhams.padRight(2, '0')}');
  }

  String? validate({
    required String name,
    required int? amountInDirhams,
    required String? category,
  }) {
    if (name.trim().isEmpty || category == null) return requiredFieldsError;

    if (amountInDirhams == null || amountInDirhams <= 0) return amountError;

    if (!categories.contains(category)) return 'Select a valid category.';

    return null;
  }
}
