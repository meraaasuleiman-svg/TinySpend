class PurchaseValidator {
  const PurchaseValidator();

  static const categories = ['Food', 'Transport', 'Other'];
  static const requiredFieldsError = 'Enter name, amount and category.';
  static const amountError = 'Enter a positive amount with up to 2 decimals.';

  static final _amountPattern = RegExp(
    r'^([0-9]+)(?:\.([0-9]{0,2}))?$|^\.([0-9]{1,2})$',
  );

  int? parseAmount(String input) {
    final match = _amountPattern.firstMatch(input.trim());
    if (match == null) return null;

    // Store hundredths of a riyal so adding prices stays exact.
    final riyals = match.group(1) ?? '0';
    final dirhams = match.group(2) ?? match.group(3) ?? '';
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
