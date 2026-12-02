import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tinyspend/data/database_helper.dart';
import 'package:tinyspend/models/purchase.dart';

void main() {
  sqfliteFfiInit();
  final factory = databaseFactoryFfiNoIsolate;

  late Directory directory;
  late String databasePath;
  late DatabaseHelper store;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('tinyspend_test_');
    databasePath = path.join(directory.path, 'test.db');
    store = DatabaseHelper.forTesting(factory, databasePath);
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

      final saved = await store.insertPurchase(
        const Purchase('  Notebook  ', 2000, 'Other'),
      );
      await store.close();

      final reopened = await store.getPurchases();
      expect(reopened.last.name, 'Notebook');
      expect(reopened.last.id, saved);
      expect(reopened.last.amountInDirhams, 2000);

      await store.updatePurchase(
        saved,
        Purchase('Train ticket', 1875, 'Transport', id: saved),
      );
      await store.close();

      final edited = (await store.getPurchases()).last;
      expect(edited.id, saved);
      expect(edited.name, 'Train ticket');
      expect(edited.category, 'Transport');
      expect(edited.formattedAmount, '18.75');

      for (final purchase in await store.getPurchases()) {
        await store.deletePurchase(purchase.id!);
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
      store.insertPurchase(const Purchase('Tea', 150, 'Books')),
      throwsArgumentError,
    );
    await expectLater(
      store.insertPurchase(const Purchase('Tea', 0, 'Food')),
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
      await expectLater(
        db.insert('categories', {'name': 'Food'}),
        throwsA(isA<DatabaseException>()),
      );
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

  test(
    'opens an existing version 1 database without changing its rows',
    () async {
      final oldDb = await factory.openDatabase(
        databasePath,
        options: OpenDatabaseOptions(version: 1),
      );
      await oldDb.execute(
        'CREATE TABLE categories (id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE)',
      );
      await oldDb.execute("""
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL CHECK (length(trim(name)) > 0),
        amount INTEGER NOT NULL CHECK (typeof(amount) = 'integer' AND amount > 0),
        category_id INTEGER NOT NULL REFERENCES categories(id)
      )
    """);
      await oldDb.execute(
        'CREATE INDEX expenses_category ON expenses(category_id)',
      );
      await oldDb.insert('categories', {'id': 7, 'name': 'Food'});
      await oldDb.insert('expenses', {
        'id': 42,
        'name': 'Existing lunch',
        'amount': 1999,
        'category_id': 7,
      });
      await oldDb.close();

      final purchases = await store.getPurchases();
      expect(purchases, hasLength(1));
      expect(purchases.single.id, 42);
      expect(purchases.single.category, 'Food');
      expect(purchases.single.amountInDirhams, 1999);
      expect(await (await store.database).getVersion(), 1);
      expect(
        await (await store.database).rawQuery('PRAGMA foreign_key_check'),
        isEmpty,
      );
    },
  );

  test('missing IDs cannot change other rows', () async {
    await expectLater(
      store.updatePurchase(
        999,
        const Purchase('Missing', 150, 'Food', id: 999),
      ),
      throwsStateError,
    );
    await expectLater(store.deletePurchase(999), throwsStateError);
    expect(await store.getPurchases(), hasLength(3));
  });
}
