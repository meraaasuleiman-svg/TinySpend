import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../models/purchase.dart';
import '../widgets/app_drawer.dart';
import '../widgets/purchase_card.dart';
import 'purchase_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Purchase> _purchases = [
    const Purchase('Coffee', 1500, 'Food'),
    const Purchase('Bus card', 2200, 'Transport'),
    const Purchase('Snack', 550, 'Food'),
  ];

  Future<void> _openPurchase([Purchase? purchase]) async {
    // Keep the Home confirmation from covering the purchase form.
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    final saved = await Navigator.push<Purchase>(
      context,
      MaterialPageRoute(
        builder: (context) => PurchaseScreen(purchase: purchase),
      ),
    );

    // Going back without saving leaves the list alone.
    if (!mounted || saved == null) return;

    setState(() {
      if (purchase == null) {
        _purchases.add(saved);
      } else {
        _purchases[_purchases.indexOf(purchase)] = saved;
      }
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Purchase saved'),
          backgroundColor: Color(0xFF304338),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _deletePurchase(Purchase purchase) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black38,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete purchase?'),
        content: Text(
          'Delete ${purchase.name} (QAR ${purchase.formattedAmount})?',
        ),
        actionsAlignment: MainAxisAlignment.start,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF2F2EF),
              foregroundColor: AppColors.text,
            ),
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;
    setState(() => _purchases.remove(purchase));
  }

  void _openAbout() {
    Navigator.pop(context);
    showDialog<void>(
      context: context,
      barrierColor: const Color(0x55263B2D),
      builder: (dialogContext) => AlertDialog(
        title: const Text('About TinySpend', textAlign: TextAlign.center),
        content: const Text(
          'A simple offline app to track small purchases in QAR.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(120, 40)),
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _purchaseList(List<Purchase> purchases, String emptyMessage) {
    if (purchases.isEmpty) {
      return Center(child: Text(emptyMessage, textAlign: TextAlign.center));
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 20, bottom: 84),
      itemCount: purchases.length,
      itemBuilder: (context, index) {
        final purchase = purchases[index];
        return PurchaseCard(
          key: ObjectKey(purchase),
          purchase: purchase,
          onEdit: () => _openPurchase(purchase),
          onDelete: () => _deletePurchase(purchase),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // The Under QAR 20 tab changes the list, but the total always uses all purchases.
    final total = _purchases.fold(BigInt.zero, (sum, purchase) {
      return sum + BigInt.from(purchase.amountInDirhams);
    });
    final underTwenty = _purchases.where(
      (purchase) => purchase.amountInDirhams < 2000,
    );

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'TinySpend',
            style: TextStyle(color: AppColors.green, fontSize: 20),
          ),
        ),
        drawer: AppDrawer(
          onHome: () => Navigator.pop(context),
          onAbout: _openAbout,
        ),
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(right: 2, bottom: 16),
          child: FloatingActionButton(
            tooltip: 'Add purchase',
            onPressed: () => _openPurchase(),
            backgroundColor: AppColors.green,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: const CircleBorder(),
            child: const Icon(Icons.add),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      constraints: const BoxConstraints(minHeight: 118),
                      padding: const EdgeInsets.fromLTRB(16, 17, 16, 16),
                      decoration: BoxDecoration(
                        color: AppColors.sage,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Spent (All)'),
                          const SizedBox(height: 13),
                          Text(
                            'QAR ${Purchase.formatAmount(total)}',
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    TabBar(
                      labelColor: Colors.white,
                      unselectedLabelColor: AppColors.text,
                      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                      labelStyle: const TextStyle(fontWeight: FontWeight.w600),
                      dividerColor: Colors.transparent,
                      indicatorPadding: const EdgeInsets.symmetric(
                        horizontal: 3,
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicator: BoxDecoration(
                        color: AppColors.green,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      tabs: const [
                        Tab(height: 44, text: 'All'),
                        Tab(height: 44, text: 'Under QAR 20'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _purchaseList(_purchases, 'No purchases yet.'),
                          _purchaseList(
                            underTwenty.toList(),
                            'No purchases under QAR 20.',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
