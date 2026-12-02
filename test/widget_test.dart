import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tinyspend/data/purchase_store.dart';
import 'package:tinyspend/main.dart';
import 'package:tinyspend/models/purchase.dart';

void main() {
  testWidgets('The filter leaves the overall total unchanged', (tester) async {
    await _showApp(tester);

    expect(find.text('QAR 42.50'), findsOneWidget);
    expect(find.text('Bus card'), findsOneWidget);

    await tester.tap(find.text('Under QAR 20'));
    await tester.pumpAndSettle();

    expect(find.text('QAR 42.50'), findsOneWidget);
    expect(find.text('Bus card'), findsNothing);
    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('Snack'), findsOneWidget);
  });

  testWidgets('The form validates, saves, and prefills an existing purchase', (
    tester,
  ) async {
    await _showApp(tester);

    await tester.tap(find.byTooltip('Add purchase'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Purchase'));
    await tester.pumpAndSettle();
    expect(find.text('Enter name, amount and category.'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Notebook');
    await tester.enterText(fields.at(1), '20.00');
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Other').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Purchase'));
    await tester.pumpAndSettle();

    expect(find.text('Purchase saved'), findsOneWidget);
    expect(find.text('QAR 62.50'), findsOneWidget);
    expect(find.text('Notebook'), findsOneWidget);

    await tester.tap(find.text('Under QAR 20'));
    await tester.pumpAndSettle();
    expect(find.text('Notebook'), findsNothing);

    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit Purchase'), findsOneWidget);
    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('15.00'), findsOneWidget);

    await tester.enterText(fields.at(1), '25.00');
    await tester.tap(find.text('Save Purchase'));
    await tester.pumpAndSettle();
    expect(find.text('QAR 72.50'), findsOneWidget);
    expect(find.text('Coffee'), findsNothing);
  });

  testWidgets('Drawer, back navigation, and delete confirmation work', (
    tester,
  ) async {
    await _showApp(tester);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();
    expect(find.text('About TinySpend'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add purchase'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Discard this');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('QAR 42.50'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete Coffee'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Coffee (QAR 15.00)?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Coffee'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete Coffee'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Coffee'), findsNothing);
    expect(find.text('QAR 27.50'), findsOneWidget);
  });

  testWidgets('Home and purchase form fit a compact phone', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 480));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await _showApp(tester);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Add purchase'));
    await tester.pumpAndSettle();
    final saveButton = find.text('Save Purchase');
    await tester.scrollUntilVisible(
      saveButton,
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(saveButton.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home can retry after the database fails to load', (
    tester,
  ) async {
    final store = _TestPurchaseStore()..failLoad = true;
    await _showApp(tester, store);

    expect(find.text('Could not load purchases.'), findsOneWidget);
    store.failLoad = false;

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('QAR 42.50'), findsOneWidget);
    expect(find.text('Could not load purchases.'), findsNothing);
  });

  testWidgets('A failed save keeps the entered values available for retry', (
    tester,
  ) async {
    final store = _TestPurchaseStore()..failSave = true;
    await _showApp(tester, store);

    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Tea');

    await tester.tap(find.text('Save Purchase'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not save this purchase. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Tea'), findsOneWidget);
    expect(find.text('Purchase saved'), findsNothing);

    store.failSave = false;
    await tester.tap(find.text('Save Purchase'));
    await tester.pumpAndSettle();

    expect(find.text('Tea'), findsOneWidget);
    expect(find.text('Purchase saved'), findsOneWidget);
  });

  testWidgets('A failed delete keeps the purchase and total on Home', (
    tester,
  ) async {
    final store = _TestPurchaseStore()..failDelete = true;
    await _showApp(tester, store);

    await tester.tap(find.byTooltip('Delete Coffee'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not delete this purchase. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('QAR 42.50'), findsOneWidget);
  });

  testWidgets(
    'A successful save followed by a read error retries only the read',
    (tester) async {
      final store = _TestPurchaseStore();
      await _showApp(tester, store);

      await tester.tap(find.byTooltip('Add purchase'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Tea');
      await tester.enterText(fields.at(1), '5.00');
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Other').last);
      await tester.pumpAndSettle();

      store.failLoad = true;
      await tester.tap(find.text('Save Purchase'));
      await tester.pumpAndSettle();
      expect(
        find.text('Purchase saved. Could not refresh the list.'),
        findsOneWidget,
      );
      expect(find.text('Could not load purchases.'), findsOneWidget);
      expect(store.inserts, 1);

      store.failLoad = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Tea'), findsOneWidget);
      expect(find.text('QAR 47.50'), findsOneWidget);
      expect(store.inserts, 1);
    },
  );

  testWidgets('A pending update disables Save and refreshes when it finishes', (
    tester,
  ) async {
    final pending = Completer<void>();
    final store = _TestPurchaseStore()..pendingWrite = pending;
    await _showApp(tester, store);

    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Purchase'));
    await tester.pump();

    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Saving…'),
    );
    expect(button.onPressed, isNull);
    expect(store.updates, 1);

    pending.complete();
    await tester.pumpAndSettle();
    expect(find.text('Purchase saved'), findsOneWidget);
    expect(store.updates, 1);
  });

  testWidgets(
    'Deleting the last purchase displays an empty list and zero total',
    (tester) async {
      final store = _TestPurchaseStore();
      store._purchases.removeRange(1, store._purchases.length);
      await _showApp(tester, store);

      await tester.tap(find.byTooltip('Delete Coffee'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('No purchases yet.'), findsOneWidget);
      expect(find.text('QAR 0.00'), findsOneWidget);
    },
  );

  testWidgets('A confirmed deletion followed by a read error is not repeated', (
    tester,
  ) async {
    final store = _TestPurchaseStore();
    await _showApp(tester, store);

    await tester.tap(find.byTooltip('Delete Coffee'));
    await tester.pumpAndSettle();
    store.failLoad = true;
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(
      find.text('Purchase deleted. Could not refresh the list.'),
      findsOneWidget,
    );
    expect(store.deletes, 1);

    store.failLoad = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Coffee'), findsNothing);
    expect(find.text('QAR 27.50'), findsOneWidget);
    expect(store.deletes, 1);
  });
}

Future<void> _showApp(WidgetTester tester, [_TestPurchaseStore? store]) async {
  await tester.pumpWidget(TinySpendApp(store: store ?? _TestPurchaseStore()));
  await tester.pumpAndSettle();
}

class _TestPurchaseStore implements PurchaseStore {
  final _purchases = [
    const Purchase('Coffee', 1500, 'Food', id: 1),
    const Purchase('Bus card', 2200, 'Transport', id: 2),
    const Purchase('Snack', 550, 'Food', id: 3),
  ];
  int _nextId = 4;
  int inserts = 0;
  int updates = 0;
  int deletes = 0;
  Completer<void>? pendingWrite;
  bool failLoad = false;
  bool failSave = false;
  bool failDelete = false;

  @override
  Future<List<Purchase>> getPurchases() async {
    if (failLoad) throw StateError('Read failed');
    return List.of(_purchases);
  }

  @override
  Future<int> insertPurchase(Purchase purchase) async {
    if (failSave) throw StateError('Write failed');
    inserts++;
    final id = _nextId++;
    _purchases.add(
      Purchase(
        purchase.name,
        purchase.amountInDirhams,
        purchase.category,
        id: id,
      ),
    );
    return id;
  }

  @override
  Future<int> updatePurchase(int id, Purchase purchase) async {
    if (failSave) throw StateError('Write failed');
    updates++;
    await pendingWrite?.future;
    final index = _purchases.indexWhere((item) => item.id == id);
    _purchases[index] = purchase;
    return 1;
  }

  @override
  Future<int> deletePurchase(int id) async {
    if (failDelete) throw StateError('Delete failed');
    deletes++;
    _purchases.removeWhere((item) => item.id == id);
    return 1;
  }
}
