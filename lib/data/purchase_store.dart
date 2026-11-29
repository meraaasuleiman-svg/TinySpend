import '../models/purchase.dart';

abstract class PurchaseStore {
  Future<List<Purchase>> getPurchases();
  Future<Purchase> savePurchase(Purchase purchase);
  Future<void> deletePurchase(Purchase purchase);
}
