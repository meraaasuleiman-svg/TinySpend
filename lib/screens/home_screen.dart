import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../data/purchase_store.dart';
import '../models/purchase.dart';
import '../widgets/app_drawer.dart';
import '../widgets/purchase_card.dart';
import 'purchase_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final PurchaseStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Purchase> _purchases = [];
  bool _loading = true;
  bool _loadFailed = false;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _loadPurchases();
  }

  Future<void> _loadPurchases() async {
    try {
      final purchases = await widget.store.getPurchases();
      if (!mounted) return;
      setState(() {
        _purchases = purchases;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  void _retryLoading() {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    _loadPurchases();
  }

  Future<void> _openPurchase([Purchase? purchase]) async {
    // Keep the Home confirmation from covering the purchase form.
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    final saved = await Navigator.push<Purchase>(
      context,
      MaterialPageRoute(
        builder: (context) => PurchaseScreen(
          purchase: purchase,
          onSave: widget.store.savePurchase,
        ),
      ),
    );

    // Going back without saving leaves the list alone.
    if (!mounted || saved == null) return;

    setState(() {
      final index = _purchases.indexWhere((item) => item.id == saved.id);
      if (index == -1) {
        _purchases.add(saved);
      } else {
        _purchases[index] = saved;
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

    if (!mounted || confirmed != true || _deleting) return;
    setState(() => _deleting = true);

    try {
      await widget.store.deletePurchase(purchase);
      if (!mounted) return;
      setState(() => _purchases.removeWhere((item) => item.id == purchase.id));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not delete this purchase. Please try again.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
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
          key: ValueKey(purchase.id),
          purchase: purchase,
          onEdit: _deleting ? null : () => _openPurchase(purchase),
          onDelete: _deleting ? null : () => _deletePurchase(purchase),
        );
      },
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadFailed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Could not load purchases.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _retryLoading,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    // The Under QAR 20 tab changes the list, but the total always uses all purchases.
    final total = _purchases.fold(BigInt.zero, (sum, purchase) {
      return sum + BigInt.from(purchase.amountInDirhams);
    });
    final underTwenty = _purchases.where(
      (purchase) => purchase.amountInDirhams < 2000,
    );

    return Center(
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
                indicatorPadding: const EdgeInsets.symmetric(horizontal: 3),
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
    );
  }

  @override
  Widget build(BuildContext context) {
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
            onPressed: _loading || _loadFailed || _deleting
                ? null
                : () => _openPurchase(),
            backgroundColor: AppColors.green,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: const CircleBorder(),
            child: const Icon(Icons.add),
          ),
        ),
        body: SafeArea(child: _buildBody()),
      ),
    );
  }
}
