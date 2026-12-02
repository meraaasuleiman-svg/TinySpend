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
  State<HomeScreen> createState() {
    return _HomeScreenState();
  }
}

class _HomeScreenState extends State<HomeScreen> {
  List<Purchase> _purchases = [];
  bool _loading = true;
  bool _loadFailed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadPurchases();
  }

  Future<bool> _loadPurchases() async {
    try {
      List<Purchase> purchases = await widget.store.getPurchases();
      if (!mounted) {
        return false;
      }
      setState(() {
        _purchases = purchases;
        _loading = false;
        _loadFailed = false;
        _busy = false;
      });
      return true;
    } catch (_) {
      if (!mounted) {
        return false;
      }
      setState(() {
        _loading = false;
        _loadFailed = true;
        _busy = false;
      });
      return false;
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
    if (_busy) {
      return;
    }
    // Keep the old save message from covering the form.
    ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    MaterialPageRoute<bool> route = MaterialPageRoute<bool>(
      builder: (BuildContext context) {
        return PurchaseScreen(purchase: purchase, store: widget.store);
      },
    );
    bool? saved = await Navigator.push<bool>(context, route);

    // Back returns no result, so reload only after a confirmed save.
    if (!mounted || saved != true) {
      return;
    }
    setState(() {
      _busy = true;
    });
    bool refreshed = await _loadPurchases();
    if (!mounted) {
      return;
    }
    if (refreshed) {
      _showMessage('Purchase saved', color: const Color(0xFF304338));
    } else {
      _showMessage('Purchase saved. Could not refresh the list.');
    }
  }

  void _showMessage(String message, {Color? color}) {
    ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _deletePurchase(Purchase purchase) async {
    int? id = purchase.id;
    if (id == null || _busy) {
      return;
    }

    bool? confirmed = await _confirmDeletion(purchase);

    // Canceling or dismissing the dialog leaves the purchase in place.
    if (!mounted || confirmed != true || _busy) {
      return;
    }
    setState(() {
      _busy = true;
    });

    try {
      await widget.store.deletePurchase(id);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
      });
      _showMessage('Could not delete this purchase. Please try again.');
      return;
    }

    if (!mounted) {
      return;
    }
    bool refreshed = await _loadPurchases();
    if (!mounted) {
      return;
    }
    if (!refreshed) {
      _showMessage('Purchase deleted. Could not refresh the list.');
    }
  }

  Future<bool?> _confirmDeletion(Purchase purchase) {
    return showDialog<bool>(
      context: context,
      barrierColor: Colors.black38,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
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
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _openAbout() {
    // Close the drawer before showing About.
    Navigator.pop(context);
    showDialog<void>(
      context: context,
      barrierColor: const Color(0x55263B2D),
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('About TinySpend', textAlign: TextAlign.center),
          content: const Text(
            'A simple offline app to track small purchases in QAR.',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(120, 40)),
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _purchaseList(List<Purchase> purchases, String emptyMessage) {
    if (purchases.isEmpty) {
      return Center(child: Text(emptyMessage, textAlign: TextAlign.center));
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 20, bottom: 84),
      itemCount: purchases.length,
      itemBuilder: (BuildContext context, int index) {
        Purchase purchase = purchases[index];
        return _purchaseCard(purchase);
      },
    );
  }

  PurchaseCard _purchaseCard(Purchase purchase) {
    VoidCallback? onEdit;
    VoidCallback? onDelete;
    if (!_busy) {
      onEdit = () {
        _openPurchase(purchase);
      };
      onDelete = () {
        _deletePurchase(purchase);
      };
    }

    return PurchaseCard(
      key: ValueKey(purchase.id),
      purchase: purchase,
      onEdit: onEdit,
      onDelete: onDelete,
    );
  }

  // Use BigInt so the total can exceed SQLite's limit for one purchase.
  BigInt _totalSpending() {
    BigInt total = BigInt.zero;
    for (Purchase purchase in _purchases) {
      total += BigInt.from(purchase.amountInDirhams);
    }
    return total;
  }

  // QAR 20 is 2,000 dirhams. Exactly QAR 20 stays outside this tab.
  List<Purchase> _purchasesUnderTwenty() {
    List<Purchase> purchases = [];
    for (Purchase purchase in _purchases) {
      if (purchase.amountInDirhams < 2000) {
        purchases.add(purchase);
      }
    }
    return purchases;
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

    BigInt total = _totalSpending();
    List<Purchase> underTwenty = _purchasesUnderTwenty();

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
                    _purchaseList(underTwenty, 'No purchases under QAR 20.'),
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
    VoidCallback? onAddPurchase;
    if (!_loading && !_loadFailed && !_busy) {
      onAddPurchase = _openPurchase;
    }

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
          onHome: () {
            Navigator.pop(context);
          },
          onAbout: _openAbout,
        ),
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(right: 2, bottom: 16),
          child: FloatingActionButton(
            tooltip: 'Add purchase',
            onPressed: onAddPurchase,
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
