import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tinyspend/main.dart';

void main() {
  testWidgets('The filter leaves the overall total unchanged', (tester) async {
    await tester.pumpWidget(const TinySpendApp());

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
    await tester.pumpWidget(const TinySpendApp());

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
    await tester.pumpWidget(const TinySpendApp());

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

    await tester.pumpWidget(const TinySpendApp());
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
}
