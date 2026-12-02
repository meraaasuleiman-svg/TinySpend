import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../data/purchase_store.dart';
import '../models/purchase.dart';
import '../models/purchase_validator.dart';

class PurchaseScreen extends StatefulWidget {
  const PurchaseScreen({super.key, this.purchase, required this.store});

  final Purchase? purchase;
  final PurchaseStore store;

  @override
  State<PurchaseScreen> createState() {
    return _PurchaseScreenState();
  }
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  static const PurchaseValidator _validator = PurchaseValidator();

  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  String? _category;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    Purchase? purchase = widget.purchase;
    _nameController = TextEditingController(text: purchase?.name);
    _amountController = TextEditingController(text: purchase?.formattedAmount);
    _category = purchase?.category;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _savePurchase() async {
    if (_saving) {
      return;
    }

    String name = _nameController.text.trim();
    String amountText = _amountController.text.trim();
    int? amount = _validator.parseAmount(amountText);
    String? category = _category;
    String? error;
    if (amountText.isEmpty) {
      error = PurchaseValidator.requiredFieldsError;
    } else {
      error = _validator.validate(
        name: name,
        amountInDirhams: amount,
        category: category,
      );
    }

    if (error != null || amount == null || category == null) {
      setState(() {
        _error = error;
      });
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      // A new purchase has no database ID yet.
      int? id = widget.purchase?.id;
      Purchase purchase = Purchase(name, amount, category, id: id);
      if (id == null) {
        await widget.store.insertPurchase(purchase);
      } else {
        await widget.store.updatePurchase(id, purchase);
      }
      if (!mounted) {
        return;
      }

      // Return true so Home reloads the list after the write.
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
        _error = 'Could not save this purchase. Please try again.';
      });
    }
  }

  InputDecoration _fieldDecoration({String? hint, String? label}) {
    OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: AppColors.fieldBorder),
    );
    return InputDecoration(
      hintText: hint,
      labelText: label,
      floatingLabelBehavior: FloatingLabelBehavior.never,
      labelStyle: const TextStyle(color: Color(0xFF89958C)),
      hintStyle: const TextStyle(color: Color(0xFF737D76)),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: border,
      enabledBorder: border,
    );
  }

  List<DropdownMenuItem<String>> _categoryItems() {
    List<DropdownMenuItem<String>> items = [];
    for (String category in PurchaseValidator.categories) {
      items.add(
        DropdownMenuItem<String>(value: category, child: Text(category)),
      );
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    const TextStyle labelStyle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );

    String title;
    if (widget.purchase == null) {
      title = 'Add Purchase';
    } else {
      title = 'Edit Purchase';
    }

    String saveLabel;
    VoidCallback? onSave;
    ValueChanged<String?>? onCategoryChanged;
    if (_saving) {
      saveLabel = 'Saving…';
    } else {
      saveLabel = 'Save Purchase';
      onSave = _savePurchase;
      onCategoryChanged = (String? value) {
        _category = value;
      };
    }

    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 42, 24, 32),
                children: [
                  const Text('Purchase name', style: labelStyle),
                  const SizedBox(height: 11),
                  TextFormField(
                    controller: _nameController,
                    enabled: !_saving,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    decoration: _fieldDecoration(hint: 'e.g. Coffee'),
                  ),
                  const SizedBox(height: 29),
                  const Text('Amount (QAR)', style: labelStyle),
                  const SizedBox(height: 11),
                  TextFormField(
                    controller: _amountController,
                    enabled: !_saving,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.done,
                    decoration: _fieldDecoration(hint: 'e.g. 15.00'),
                  ),
                  const SizedBox(height: 39),
                  const Text('Category', style: labelStyle),
                  const SizedBox(height: 11),
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    isExpanded: true,
                    iconEnabledColor: AppColors.green,
                    decoration: _fieldDecoration(label: 'Select category'),
                    items: _categoryItems(),
                    onChanged: onCategoryChanged,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      _error ?? '',
                      style: const TextStyle(
                        color: AppColors.red,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 44),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                    ),
                    onPressed: onSave,
                    child: Text(saveLabel),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
