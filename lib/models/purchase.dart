class Purchase {
  const Purchase(this.name, this.amountInDirhams, this.category);

  final String name;
  final int amountInDirhams;
  final String category;

  String get formattedAmount => formatAmount(BigInt.from(amountInDirhams));

  static String formatAmount(BigInt amountInDirhams) {
    final digits = amountInDirhams.toString().padLeft(3, '0');
    final decimalPoint = digits.length - 2;
    return '${digits.substring(0, decimalPoint)}.${digits.substring(decimalPoint)}';
  }
}
