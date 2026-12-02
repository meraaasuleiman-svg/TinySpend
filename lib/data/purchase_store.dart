import '../models/purchase.dart';

// The screens use this interface with SQLite or a test store.
abstract class PurchaseStore {
  Future<List<Purchase>> getPurchases();
  Future<int> insertPurchase(Purchase purchase);
  Future<int> updatePurchase(int id, Purchase purchase);
  Future<int> deletePurchase(int id);
}
