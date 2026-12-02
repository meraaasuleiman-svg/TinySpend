class Purchase {
  const Purchase(this.name, this.amountInDirhams, this.category, {this.id});

// we put factory constructor bcz we want to return the instance of the class
// as well as the database needs to return the data as a map when its retreiving from database
  factory Purchase.fromMap(Map<String, Object?> row) {
    return Purchase(
      row['name'] as String, // we are type casting bcz we tell dart thats the expected value for the retrieved value
      row['amount'] as int,
      row['category'] as String,
      id: row['id'] as int,
    );
  }

  final int? id;
  final String name;
  final int amountInDirhams;
  final String category;

// database needs the object sent to be in a map to understand
  Map<String, Object> toMap(int categoryId) { //  we store the categoryId and not the name
    return {
      'name': name.trim(),
      'amount': amountInDirhams,
      'category_id': categoryId,
    };
  }

  String get formattedAmount => formatAmount(BigInt.from(amountInDirhams));

  static String formatAmount(BigInt amountInDirhams) {
    String digits = amountInDirhams.toString().padLeft(3, '0'); // converts the int to a string then it works to make sure it has 3 digits
    int decimalPoint = digits.length - 2; // then it looks for the decimal point 
    return '${digits.substring(0, decimalPoint)}.${digits.substring(decimalPoint)}';
  }
}
