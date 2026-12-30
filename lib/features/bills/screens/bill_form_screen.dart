import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_input.dart';
import '../models/bill.dart';
import '../providers/bill_provider.dart';

/// Formulir tambah atau edit tagihan. Hapus ada di mode edit.
class BillFormScreen extends StatefulWidget {
  const BillFormScreen({super.key, this.bill});

  /// Diisi saat mengedit. Null berarti tagihan baru.
  final Bill? bill;

  @override
  State<BillFormScreen> createState() => _BillFormScreenState();
}

class _BillFormScreenState extends State<BillFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _dueText = TextEditingController();

  late final BillProvider _provider = context.read<BillProvider>();
  late final DateTime _today = DateUtils.dateOnly(DateTime.now());
  DateTime? _due;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    final old = widget.bill;
    if (old != null) {
      _name.text = old.name;
      _amount.text = CurrencyFormatter.formatAngka(old.amount);
      _due = old.dueDate;
      _dueText.text = DateFormatter.panjang(old.dueDate);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _dueText.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final first = _provider.period?.startDate ?? _today;
    final last = DateUtils.addDaysToDate(_today, 366);
    var initial = _due ?? _today;
    if (initial.isBefore(first)) initial = first;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
      helpText: 'Tanggal jatuh tempo',
    );
    if (picked == null || !mounted) return;

    setState(() => _due = picked);
    _dueText.text = DateFormatter.panjang(picked);
  }

  /// Menjalankan simpan atau hapus, lalu menutup halaman kalau berhasil.
  Future<void> _run(
    Future<void> Function() action, {
    required String success,
    required String error,
  }) async {
    setState(() => _isBusy = true);
    try {
      await action();
    } catch (_) {
      if (!mounted) return;
      setState(() => _isBusy = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(success)));
    Navigator.of(context).pop();
  }

  Future<void> _submit() async {
    if (_isBusy || !_formKey.currentState!.validate()) return;

    final old = widget.bill;
    final name = _name.text;
    final amount = CurrencyFormatter.parse(_amount.text)!;
    final due = _due!;
    await _run(
      () => old == null
          ? _provider.add(name: name, amount: amount, dueDate: due)
          : _provider.update(old, name: name, amount: amount, dueDate: due),
      success: 'Tagihan tersimpan.',
      error: 'Gagal menyimpan, coba lagi.',
    );
  }

  Future<void> _delete(Bill bill) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Hapus tagihan?'),
        content: Text('Tagihan "${bill.name}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await _run(
      () => _provider.delete(bill.id!),
      success: 'Tagihan dihapus.',
      error: 'Gagal menghapus, coba lagi.',
    );
  }

  static String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Nama tagihan wajib diisi';
    if (name.length > 40) return 'Nama maksimal 40 huruf';
    return null;
  }

  static String? _validateAmount(String? value) {
    final amount = CurrencyFormatter.parse(value ?? '');
    if (amount == null) return 'Nominal wajib diisi';
    if (amount <= 0) return 'Nominal harus lebih dari Rp0';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    final bill = widget.bill;

    return Scaffold(
      appBar: AppBar(
        title: Text(bill == null ? 'Tambah Tagihan' : 'Edit Tagihan'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomInput(
                  label: 'Nama tagihan',
                  controller: _name,
                  validator: _validateName,
                ),
                gap,
                CustomInput(
                  label: 'Nominal',
                  controller: _amount,
                  prefixText: 'Rp ',
                  keyboardType: TextInputType.number,
                  inputFormatters: [RupiahInputFormatter()],
                  validator: _validateAmount,
                ),
                gap,
                CustomInput(
                  label: 'Jatuh tempo',
                  controller: _dueText,
                  readOnly: true,
                  onTap: _pickDue,
                  validator: (_) =>
                      _due == null ? 'Jatuh tempo wajib diisi' : null,
                ),
                const SizedBox(height: 24),
                CustomButton(
                  label: 'Simpan',
                  isLoading: _isBusy,
                  onPressed: _submit,
                ),
                if (bill != null) ...[
                  const SizedBox(height: 12),
                  CustomButton(
                    label: 'Hapus',
                    icon: Icons.delete_outline,
                    isDanger: true,
                    onPressed: _isBusy ? null : () => _delete(bill),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
