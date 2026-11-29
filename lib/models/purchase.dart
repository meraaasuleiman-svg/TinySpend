class Purchase {
  const Purchase(this.name, this.amountInDirhams, this.category, {this.id});

  factory Purchase.fromMap(Map<String, Object?> row) {
    return Purchase(
      row['name'] as String,
      row['amount'] as int,
      row['category'] as String,
      id: row['id'] as int,
    );
  }

  final int? id;
  final String name;
  final int amountInDirhams;
  final String category;

  Map<String, Object> toMap(int categoryId) {
    return {
      'name': name.trim(),
      'amount': amountInDirhams,
      'category_id': categoryId,
    };
  }

  String get formattedAmount => formatAmount(BigInt.from(amountInDirhams));

  static String formatAmount(BigInt amountInDirhams) {
    final digits = amountInDirhams.toString().padLeft(3, '0');
    final decimalPoint = digits.length - 2;
    return '${digits.substring(0, decimalPoint)}.${digits.substring(decimalPoint)}';
  }
}
