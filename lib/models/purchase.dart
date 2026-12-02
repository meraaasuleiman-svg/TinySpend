class Purchase {
  const Purchase(this.name, this.amountInDirhams, this.category, {this.id});

  factory Purchase.fromMap(Map<String, Object?> row) {
    String name = row['name'] as String;
    int amountInDirhams = row['amount'] as int;
    String category = row['category'] as String;
    int id = row['id'] as int;

    return Purchase(name, amountInDirhams, category, id: id);
  }

  final int? id;
  final String name;
  final int amountInDirhams;
  final String category;

  // Store the category ID so purchases can share the same category.
  Map<String, Object> toMap(int categoryId) {
    return {
      'name': name.trim(),
      'amount': amountInDirhams,
      'category_id': categoryId,
    };
  }

  String get formattedAmount {
    BigInt amount = BigInt.from(amountInDirhams);
    return formatAmount(amount);
  }

  static String formatAmount(BigInt amountInDirhams) {
    String digits = amountInDirhams.toString();
    // Pad short amounts so 5 dirhams displays as 0.05.
    String paddedDigits = digits.padLeft(3, '0');
    int decimalPoint = paddedDigits.length - 2;
    String riyals = paddedDigits.substring(0, decimalPoint);
    String dirhams = paddedDigits.substring(decimalPoint);

    return '$riyals.$dirhams';
  }
}
