import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tinyspend/data/purchase_database.dart';
import 'package:tinyspend/models/purchase.dart';

void main() {
  sqfliteFfiInit();
  final factory = databaseFactoryFfiNoIsolate;

  late Directory directory;
  late String databasePath;
  late PurchaseDatabase store;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('tinyspend_test_');
    databasePath = path.join(directory.path, 'test.db');
    store = PurchaseDatabase(factory: factory, databasePath: databasePath);
  });

  tearDown(() async {
    await store.close();
    await directory.delete(recursive: true);
  });

  test(
    'purchases can be added, edited and deleted across database sessions',
    () async {
      final initial = await store.getPurchases();
      expect(initial.map((purchase) => purchase.name), [
        'Coffee',
        'Bus card',
        'Snack',
      ]);

      final saved = await store.savePurchase(
        const Purchase('  Notebook  ', 2000, 'Other'),
      );
      await store.close();

      final reopened = await store.getPurchases();
      expect(reopened.last.name, 'Notebook');
      expect(reopened.last.id, saved.id);
      expect(reopened.last.amountInDirhams, 2000);

      await store.savePurchase(
        Purchase('Train ticket', 1875, 'Transport', id: saved.id),
      );
      await store.close();

      final edited = (await store.getPurchases()).last;
      expect(edited.id, saved.id);
      expect(edited.name, 'Train ticket');
      expect(edited.category, 'Transport');
      expect(edited.formattedAmount, '18.75');

      for (final purchase in await store.getPurchases()) {
        await store.deletePurchase(purchase);
      }
      await store.close();

      expect(await store.getPurchases(), isEmpty);
    },
  );

  test('validates app writes and enforces SQLite constraints', () async {
    final initial = await store.getPurchases();
    expect(
      initial.where((purchase) => purchase.category == 'Food'),
      hasLength(2),
    );

    await expectLater(
      store.savePurchase(const Purchase('Tea', 150, 'Books')),
      throwsArgumentError,
    );
    await expectLater(
      store.savePurchase(const Purchase('Tea', 0, 'Food')),
      throwsArgumentError,
    );

    await store.close();
    final db = await factory.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      ),
    );
    try {
      final categories = await db.query('categories', orderBy: 'id');
      expect(categories.map((row) => row['name']), [
        'Food',
        'Transport',
        'Other',
      ]);
      final validRow = {
        'name': 'Tea',
        'amount': 150,
        'category_id': categories.first['id'],
      };
      for (final invalidField in [
        {'category_id': -1},
        {'amount': 0},
        {'amount': 1.5},
        {'name': '  '},
      ]) {
        await expectLater(
          db.insert('expenses', {...validRow, ...invalidField}),
          throwsA(isA<DatabaseException>()),
        );
      }
      expect(await db.query('expenses'), hasLength(3));
    } finally {
      await db.close();
    }
  });
}
