import 'package:flutter/material.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/custom_input.dart';

/// Nominal yang ditabung atau diambil. Hasilnya null kalau dibatalkan.
class AmountDialog extends StatefulWidget {
  const AmountDialog({super.key, required this.title, this.max});

  final String title;

  /// Batas atas saat mengambil tabungan.
  final int? max;

  @override
  State<AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<AmountDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final amount = CurrencyFormatter.parse(value ?? '') ?? 0;
    if (amount <= 0) return 'Isi lebih dari Rp0';
    final max = widget.max;
    if (max != null && amount > max) {
      return 'Maksimal ${CurrencyFormatter.format(max)}';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(CurrencyFormatter.parse(_amount.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: CustomInput(
          label: 'Nominal',
          controller: _amount,
          prefixText: 'Rp ',
          keyboardType: TextInputType.number,
          inputFormatters: [RupiahInputFormatter()],
          validator: _validate,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        TextButton(onPressed: _submit, child: const Text('Simpan')),
      ],
    );
  }
}
