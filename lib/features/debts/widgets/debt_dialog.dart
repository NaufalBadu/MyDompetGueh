import 'package:flutter/material.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/custom_input.dart';
import '../models/debt.dart';
import '../services/split_bill.dart';

/// Isian utang atau patungan. Hasilnya daftar baris yang akan disimpan,
/// null kalau dibatalkan.
class DebtDialog extends StatefulWidget {
  const DebtDialog({super.key, required this.isSplit});

  /// Patungan: saya yang membayar, dibagi rata dengan teman.
  final bool isSplit;

  @override
  State<DebtDialog> createState() => _DebtDialogState();
}

class _DebtDialogState extends State<DebtDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  DebtDirection _direction = DebtDirection.owedToMe;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  int get _total => CurrencyFormatter.parse(_amount.text) ?? 0;

  String? _validateName(String? value) {
    final names = parseNames(value ?? '');
    if (names.isEmpty) return 'Nama wajib diisi';
    if (names.any((n) => n.length > 30)) return 'Nama maksimal 30 huruf';
    return null;
  }

  String? _validateAmount(String? value) {
    final amount = CurrencyFormatter.parse(value ?? '') ?? 0;
    if (amount <= 0) return 'Isi lebih dari Rp0';
    final friends = parseNames(_name.text).length;
    if (widget.isSplit && friendShare(total: amount, friends: friends) <= 0) {
      return 'Nominal terlalu kecil untuk dibagi';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final names = widget.isSplit
        ? parseNames(_name.text)
        : [_name.text.trim()];
    final note = _note.text.trim();
    final date = DateUtils.dateOnly(DateTime.now());

    Navigator.of(context).pop([
      for (final name in names)
        Debt(
          friendName: name,
          amount: widget.isSplit
              ? friendShare(total: _total, friends: names.length)
              : _total,
          direction: widget.isSplit ? DebtDirection.owedToMe : _direction,
          note: note.isEmpty ? null : note,
          date: date,
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final friends = parseNames(_name.text).length;
    const gap = SizedBox(height: 12);

    return AlertDialog(
      title: Text(widget.isSplit ? 'Patungan' : 'Catat utang'),
      scrollable: true,
      content: Form(
        key: _formKey,
        // Supaya perkiraan bagian ikut berubah saat mengetik.
        onChanged: () => setState(() {}),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!widget.isSplit) ...[
              SegmentedButton<DebtDirection>(
                segments: const [
                  ButtonSegment(
                    value: DebtDirection.owedToMe,
                    label: Text('Dia utang'),
                  ),
                  ButtonSegment(
                    value: DebtDirection.iOwe,
                    label: Text('Aku utang'),
                  ),
                ],
                selected: {_direction},
                onSelectionChanged: (value) =>
                    setState(() => _direction = value.first),
              ),
              gap,
            ],
            CustomInput(
              label: widget.isSplit
                  ? 'Nama teman, pisahkan koma'
                  : 'Nama teman',
              controller: _name,
              validator: _validateName,
            ),
            gap,
            CustomInput(
              label: widget.isSplit ? 'Total yang kubayar' : 'Nominal',
              controller: _amount,
              prefixText: 'Rp ',
              keyboardType: TextInputType.number,
              inputFormatters: [RupiahInputFormatter()],
              validator: _validateAmount,
            ),
            gap,
            CustomInput(label: 'Catatan (opsional)', controller: _note),
            if (widget.isSplit && friends > 0 && _total > 0) ...[
              gap,
              Text(
                'Dibagi ${friends + 1} orang termasuk kamu, tiap teman '
                '${CurrencyFormatter.format(friendShare(total: _total, friends: friends))}',
              ),
            ],
          ],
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
