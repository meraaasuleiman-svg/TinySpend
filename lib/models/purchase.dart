class Purchase {
  const Purchase(this.name, this.amountInDirhams, this.category, {this.id});

  // Cast the values from the database map to the types the model needs.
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

  // The database map stores the category ID rather than its name.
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
    // Keep at least one digit before the two dirham digits.
    String paddedDigits = digits.padLeft(3, '0');
    int decimalPoint = paddedDigits.length - 2;
    String riyals = paddedDigits.substring(0, decimalPoint);
    String dirhams = paddedDigits.substring(decimalPoint);

    return '$riyals.$dirhams';
  }
}
