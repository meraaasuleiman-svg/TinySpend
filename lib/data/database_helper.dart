import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/purchase.dart';
import '../models/purchase_validator.dart';
import 'purchase_store.dart';

class DatabaseHelper implements PurchaseStore {
  DatabaseHelper._init() : _factory = databaseFactory, _databasePath = null;

  // Tests can use a separate database file.
  DatabaseHelper.forTesting(this._factory, this._databasePath);

  static final DatabaseHelper instance = DatabaseHelper._init();

  static const PurchaseValidator _validator = PurchaseValidator();
  final DatabaseFactory _factory;
  final String? _databasePath;
  Future<Database>? _opening;

  Future<Database> _initDB() async {
    String? filePath = _databasePath;
    if (filePath == null) {
      String databaseDirectory = await _factory.getDatabasesPath();
      filePath = path.join(databaseDirectory, 'tinyspend.db');
    }

    return _factory.openDatabase(
      filePath,
      options: OpenDatabaseOptions(
        version: 1,
        // Enable foreign keys for each new connection.
        onConfigure: (Database db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _createDB,
      ),
    );
  }

  // Share one database connection, even while it is still opening.
  Future<Database> get database async {
    Future<Database>? opening = _opening;
    if (opening == null) {
      opening = _initDB();
      _opening = opening;
    }

    try {
      return await opening;
    } catch (_) {
      // Clear the failed open so the next call can try again.
      if (identical(_opening, opening)) {
        _opening = null;
      }
      rethrow;
    }
  }

  Future<void> _createDB(Database db, int version) async {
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

    Map<String, int> categoryIds = {};
    for (String category in PurchaseValidator.categories) {
      int categoryId = await db.insert('categories', {'name': category});
      categoryIds[category] = categoryId;
    }

    // Add sample purchases only when SQLite creates the database.
    const List<Purchase> examples = [
      Purchase('Coffee', 1500, 'Food'),
      Purchase('Bus card', 2200, 'Transport'),
      Purchase('Snack', 550, 'Food'),
    ];
    for (Purchase purchase in examples) {
      int categoryId = categoryIds[purchase.category]!;
      Map<String, Object> values = purchase.toMap(categoryId);
      await db.insert('expenses', values);
    }
  }

  // Read each purchase with its category name for display.
  @override
  Future<List<Purchase>> getPurchases() async {
    Database db = await database;
    List<Map<String, Object?>> rows = await db.rawQuery('''
      SELECT expenses.id, expenses.name, expenses.amount,
             categories.name AS category
      FROM expenses
      JOIN categories ON expenses.category_id = categories.id
      ORDER BY expenses.id
    ''');
    List<Purchase> purchases = [];
    for (Map<String, Object?> row in rows) {
      Purchase purchase = Purchase.fromMap(row);
      purchases.add(purchase);
    }
    return purchases;
  }

  // Check the purchase and find its category ID before saving.
  Future<Map<String, Object>> _purchaseValues(
    Database db,
    Purchase purchase,
  ) async {
    String? error = _validator.validate(
      name: purchase.name,
      amountInDirhams: purchase.amountInDirhams,
      category: purchase.category,
    );
    if (error != null) {
      throw ArgumentError(error);
    }

    List<Map<String, Object?>> categories = await db.query(
      'categories',
      columns: ['id'],
      where: 'name = ?',
      whereArgs: [purchase.category],
      limit: 1,
    );
    if (categories.isEmpty) {
      throw StateError('Purchase category is missing.');
    }

    int categoryId = categories.first['id'] as int;
    return purchase.toMap(categoryId);
  }

  @override
  Future<int> insertPurchase(Purchase purchase) async {
    if (purchase.id != null) {
      throw ArgumentError('An existing purchase cannot be inserted.');
    }
    Database db = await database;
    Map<String, Object> values = await _purchaseValues(db, purchase);
    return await db.insert('expenses', values);
  }

  @override
  Future<int> updatePurchase(int id, Purchase purchase) async {
    if (purchase.id != id) {
      throw ArgumentError('Purchase ID does not match.');
    }

    Database db = await database;
    Map<String, Object> values = await _purchaseValues(db, purchase);
    int changed = await db.update(
      'expenses',
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (changed == 0) {
      throw StateError('Purchase was not found.');
    }
    return changed;
  }

  @override
  Future<int> deletePurchase(int id) async {
    Database db = await database;
    int changed = await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
    if (changed == 0) {
      throw StateError('Purchase was not found.');
    }
    return changed;
  }

  Future<void> close() async {
    Future<Database>? opening = _opening;
    if (opening == null) {
      return;
    }
    Database db = await opening;
    await db.close();
    _opening = null;
  }
}
