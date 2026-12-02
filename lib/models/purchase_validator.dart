class PurchaseValidator {
  const PurchaseValidator();

  static const List<String> categories = ['Food', 'Transport', 'Other'];
  static const String requiredFieldsError = 'Enter name, amount and category.';
  static const String amountError =
      'Enter a positive amount with up to 2 decimals.';

  // Work with decimal digits directly to avoid rounding errors.
  int? parseAmount(String input) {
    String trimmedInput = input.trim();
    List<String> parts = trimmedInput.split('.');
    if (parts.length > 2) {
      return null;
    }

    String riyals = parts.first;
    String dirhams;
    if (parts.length == 2) {
      dirhams = parts[1];
    } else {
      dirhams = '';
    }
    if (dirhams.length > 2) {
      return null;
    }

    String digits = riyals + dirhams;
    if (digits.isEmpty) {
      return null;
    }
    // These character codes only allow the digits '0' through '9'.
    for (int i = 0; i < digits.length; i++) {
      int digit = digits.codeUnitAt(i);
      if (digit < 48 || digit > 57) {
        return null;
      }
    }

    if (riyals.isEmpty) {
      riyals = '0';
    }
    // tryParse returns null if the amount is too large to store.
    String paddedDirhams = dirhams.padRight(2, '0');
    String amountInDirhams = riyals + paddedDirhams;
    return int.tryParse(amountInDirhams);
  }

  String? validate({
    required String name,
    required int? amountInDirhams,
    required String? category,
  }) {
    if (name.trim().isEmpty || category == null) {
      return requiredFieldsError;
    }

    if (amountInDirhams == null || amountInDirhams <= 0) {
      return amountError;
    }

    if (!categories.contains(category)) {
      return 'Select a valid category.';
    }

    return null;
  }
}
