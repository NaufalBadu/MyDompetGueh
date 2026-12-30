import 'package:flutter/material.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/custom_input.dart';
import '../models/savings_goal.dart';

/// Isian target. Hasilnya null kalau dibatalkan.
class GoalDialog extends StatefulWidget {
  const GoalDialog({super.key, this.goal});

  final SavingsGoal? goal;

  @override
  State<GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<GoalDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.goal?.name ?? '');
  late final _amount = TextEditingController(
    text: widget.goal == null
        ? ''
        : CurrencyFormatter.formatAngka(widget.goal!.targetAmount),
  );
  late DateTime? _date = widget.goal?.targetDate;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final current = _date;
    final picked = await showDatePicker(
      context: context,
      initialDate: current != null && !current.isBefore(today)
          ? current
          : DateUtils.addDaysToDate(today, 30),
      firstDate: today,
      lastDate: DateTime(today.year + 10),
      helpText: 'Tanggal target',
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      SavingsGoal(
        id: widget.goal?.id,
        name: _name.text.trim(),
        targetAmount: CurrencyFormatter.parse(_amount.text)!,
        savedAmount: widget.goal?.savedAmount ?? 0,
        targetDate: _date,
        createdAt: widget.goal?.createdAt ?? DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final date = _date;

    return AlertDialog(
      title: Text(widget.goal == null ? 'Target baru' : 'Ubah target'),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomInput(
              label: 'Nama target',
              controller: _name,
              validator: (value) {
                final name = value?.trim() ?? '';
                if (name.isEmpty) return 'Nama wajib diisi';
                return name.length > 30 ? 'Nama maksimal 30 huruf' : null;
              },
            ),
            const SizedBox(height: 12),
            CustomInput(
              label: 'Nominal target',
              controller: _amount,
              prefixText: 'Rp ',
              keyboardType: TextInputType.number,
              inputFormatters: [RupiahInputFormatter()],
              validator: (value) =>
                  (CurrencyFormatter.parse(value ?? '') ?? 0) > 0
                      ? null
                      : 'Isi lebih dari Rp0',
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.event),
              label: Text(
                date == null
                    ? 'Tanggal target (opsional)'
                    : DateFormatter.pendek(date),
              ),
            ),
            if (date != null)
              TextButton(
                onPressed: () => setState(() => _date = null),
                child: const Text('Hapus tanggal'),
              ),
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
