import 'package:flutter_test/flutter_test.dart';
import 'package:tinyspend/models/purchase.dart';
import 'package:tinyspend/models/purchase_validator.dart';

void main() {
  const validator = PurchaseValidator();

  test('converts QAR into exact dirhams and formats it for display', () {
    expect(validator.parseAmount(' 15.00 '), 1500);
    expect(validator.parseAmount('5.5'), 550);
    expect(validator.parseAmount('.25'), 25);
    expect(validator.parseAmount('20'), 2000);
    expect(validator.parseAmount('20.'), 2000);
    expect(const Purchase('Juice', 5, 'Food').formattedAmount, '0.05');

    final total = [10, 20].map(BigInt.from).reduce((a, b) => a + b);
    expect(Purchase.formatAmount(total), '0.30');
  });

  test('rejects invalid amounts and values too large for SQLite', () {
    for (final input in [
      '',
      ' ',
      '.',
      'NaN',
      'Infinity',
      '0.001',
      '-1',
      '+1',
      '1e2',
      '1,00',
      '0x10',
      '1..2',
      '1 .2',
    ]) {
      expect(validator.parseAmount(input), isNull, reason: input);
    }
    expect(validator.parseAmount('92233720368547758.07'), 9223372036854775807);
    expect(validator.parseAmount('92233720368547758.08'), isNull);

    expect(
      validator.validate(name: 'Tea', amountInDirhams: 0, category: 'Food'),
      PurchaseValidator.amountError,
    );
  });

  test('requires a name and a supported category', () {
    expect(
      validator.validate(name: '  ', amountInDirhams: 100, category: 'Food'),
      PurchaseValidator.requiredFieldsError,
    );
    expect(
      validator.validate(name: 'Tea', amountInDirhams: 100, category: null),
      PurchaseValidator.requiredFieldsError,
    );
    expect(
      validator.validate(name: 'Tea', amountInDirhams: 100, category: 'Books'),
      'Select a valid category.',
    );
    expect(
      validator.validate(name: 'Tea', amountInDirhams: 100, category: 'Food'),
      isNull,
    );
  });
}
