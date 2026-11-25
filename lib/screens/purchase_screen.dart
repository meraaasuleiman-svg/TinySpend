import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../models/purchase.dart';

class PurchaseScreen extends StatefulWidget {
  const PurchaseScreen({super.key, this.purchase});

  final Purchase? purchase;

  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  static const _categories = ['Food', 'Transport', 'Other'];

  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  String? _category;
  String? _error;

  @override
  void initState() {
    super.initState();
    final purchase = widget.purchase;
    _nameController = TextEditingController(text: purchase?.name);
    _amountController = TextEditingController(
      text: purchase?.amount.toStringAsFixed(2),
    );
    _category = purchase?.category;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _savePurchase() {
    final name = _nameController.text.trim();
    final amountText = _amountController.text.trim();
    final amount = double.tryParse(amountText);
    final category = _category;

    if (name.isEmpty || amountText.isEmpty || category == null) {
      setState(() => _error = 'Enter name, amount and category.');
      return;
    }

    if (amount == null ||
        !amount.isFinite ||
        amount <= 0 ||
        amount != double.tryParse(amount.toStringAsFixed(2))) {
      setState(() => _error = 'Enter a positive amount with up to 2 decimals.');
      return;
    }

    // Home updates its list when it receives this purchase.
    Navigator.pop(context, Purchase(name, amount, category));
  }

  InputDecoration _fieldDecoration({String? hint, String? label}) {
    final border = OutlineInputBorder(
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

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.purchase == null ? 'Add Purchase' : 'Edit Purchase'),
      ),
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
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: _fieldDecoration(hint: 'e.g. Coffee'),
                ),
                const SizedBox(height: 29),
                const Text('Amount (QAR)', style: labelStyle),
                const SizedBox(height: 11),
                TextFormField(
                  controller: _amountController,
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
                  items: _categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) => _category = value,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    _error ?? '',
                    style: const TextStyle(color: AppColors.red, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 44),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                  ),
                  onPressed: _savePurchase,
                  child: const Text('Save Purchase'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
