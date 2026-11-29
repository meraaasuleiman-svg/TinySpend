import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/purchase.dart';
import '../models/purchase_validator.dart';
import 'purchase_store.dart';

class PurchaseDatabase implements PurchaseStore {
  PurchaseDatabase({DatabaseFactory? factory, this.databasePath})
    : _factory = factory ?? databaseFactory;

  static const _validator = PurchaseValidator();
  final DatabaseFactory _factory;
  final String? databasePath;
  Future<Database>? _opening;

  Future<Database> _openDatabase() async {
    final filePath =
        databasePath ??
        path.join(await _factory.getDatabasesPath(), 'tinyspend.db');

    return _factory.openDatabase(
      filePath,
      options: OpenDatabaseOptions(
        version: 1,
        // SQLite checks foreign keys only when the connection enables them.
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _createTables,
      ),
    );
  }

  Future<Database> _getDatabase() async {
    final opening = _opening ??= _openDatabase();
    try {
      return await opening;
    } catch (_) {
      if (identical(_opening, opening)) _opening = null;
      rethrow;
    }
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL CHECK (length(trim(name)) > 0),
        amount INTEGER NOT NULL CHECK (typeof(amount) = 'integer' AND amount > 0),
        category_id INTEGER NOT NULL REFERENCES categories(id)
      )
    ''');

    await db.execute('CREATE INDEX expenses_category ON expenses(category_id)');

    final categoryIds = <String, int>{};
    for (final category in PurchaseValidator.categories) {
      categoryIds[category] = await db.insert('categories', {'name': category});
    }

    // These examples are added when the database is first created.
    const examples = [
      Purchase('Coffee', 1500, 'Food'),
      Purchase('Bus card', 2200, 'Transport'),
      Purchase('Snack', 550, 'Food'),
    ];
    for (final purchase in examples) {
      await db.insert(
        'expenses',
        purchase.toMap(categoryIds[purchase.category]!),
      );
    }
  }

  @override
  Future<List<Purchase>> getPurchases() async {
    final db = await _getDatabase();
    final rows = await db.rawQuery('''
      SELECT expenses.id, expenses.name, expenses.amount,
             categories.name AS category
      FROM expenses
      JOIN categories ON expenses.category_id = categories.id
      ORDER BY expenses.id
    ''');
    return rows.map(Purchase.fromMap).toList();
  }

  @override
  Future<Purchase> savePurchase(Purchase purchase) async {
    final error = _validator.validate(
      name: purchase.name,
      amountInDirhams: purchase.amountInDirhams,
      category: purchase.category,
    );
    if (error != null) throw ArgumentError(error);

    final db = await _getDatabase();
    final categories = await db.query(
      'categories',
      columns: ['id'],
      where: 'name = ?',
      whereArgs: [purchase.category],
      limit: 1,
    );
    if (categories.isEmpty) throw StateError('Purchase category is missing.');

    final values = purchase.toMap(categories.single['id'] as int);
    final existingId = purchase.id;
    final int savedId;

    if (existingId == null) {
      savedId = await db.insert('expenses', values);
    } else {
      final changed = await db.update(
        'expenses',
        values,
        where: 'id = ?',
        whereArgs: [existingId],
      );
      if (changed == 0) throw StateError('Purchase was not found.');
      savedId = existingId;
    }

    return Purchase(
      purchase.name.trim(),
      purchase.amountInDirhams,
      purchase.category,
      id: savedId,
    );
  }

  @override
  Future<void> deletePurchase(Purchase purchase) async {
    final id = purchase.id;
    if (id == null) throw ArgumentError('Purchase has not been saved.');

    final db = await _getDatabase();
    final changed = await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (changed == 0) throw StateError('Purchase was not found.');
  }

  Future<void> close() async {
    final opening = _opening;
    if (opening == null) return;
    final db = await opening;
    await db.close();
    _opening = null;
  }
}
