import 'package:flutter/material.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/custom_input.dart';

/// Batas per periode. Hasil 0 berarti batas dihapus, null berarti dibatalkan.
class LimitDialog extends StatefulWidget {
  const LimitDialog({super.key, required this.name, this.initial});

  final String name;
  final int? initial;

  @override
  State<LimitDialog> createState() => _LimitDialogState();
}

class _LimitDialogState extends State<LimitDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.initial == null
        ? ''
        : CurrencyFormatter.formatAngka(widget.initial!),
  );

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(CurrencyFormatter.parse(_amount.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Batas ${widget.name}'),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: CustomInput(
          label: 'Batas per periode',
          controller: _amount,
          prefixText: 'Rp ',
          keyboardType: TextInputType.number,
          inputFormatters: [RupiahInputFormatter()],
          validator: (value) =>
              (CurrencyFormatter.parse(value ?? '') ?? 0) > 0
                  ? null
                  : 'Isi lebih dari Rp0',
        ),
      ),
      actions: [
        if (widget.initial != null)
          TextButton(
            onPressed: () => Navigator.of(context).pop(0),
            child: const Text('Hapus batas'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        TextButton(onPressed: _submit, child: const Text('Simpan')),
      ],
    );
  }
}
