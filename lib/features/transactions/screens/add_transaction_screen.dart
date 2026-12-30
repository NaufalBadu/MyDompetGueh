import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/widgets/success_overlay.dart';
import '../../../core/models/transaction_type.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_input.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../widgets/category_grid.dart';

/// Formulir tambah atau edit transaksi.
class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key, this.transaction});

  /// Diisi saat mengedit. Null berarti transaksi baru.
  final TransactionModel? transaction;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  final _dateText = TextEditingController();

  late final TransactionProvider _provider =
      context.read<TransactionProvider>();
  late final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _date = _today;

  TransactionType _type = TransactionType.expense;
  List<CategoryModel> _categories = const [];
  int? _categoryId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final old = widget.transaction;
    if (old != null) {
      _type = old.type;
      _categoryId = old.categoryId;
      _date = old.date;
      _amount.text = CurrencyFormatter.formatAngka(old.amount);
      _note.text = old.note ?? '';
    }
    _dateText.text = DateFormatter.panjang(_date);
    _loadCategories();
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _dateText.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    final type = _type;
    final categories = await _provider.categories(type);
    // Abaikan hasil lama kalau jenisnya sudah diganti.
    if (!mounted || type != _type) return;
    setState(() => _categories = categories);
  }

  void _changeType(TransactionType type) {
    setState(() {
      _type = type;
      _categories = const [];
      _categoryId = null;
    });
    _loadCategories();
  }

  Future<void> _pickDate() async {
    // Hanya tanggal di dalam periode yang sedang berjalan.
    final start = _provider.period?.startDate ?? _today;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: start.isAfter(_today) ? _today : start,
      lastDate: _today,
      helpText: 'Tanggal transaksi',
    );
    if (picked == null || !mounted) return;

    setState(() => _date = picked);
    _dateText.text = DateFormatter.panjang(picked);
  }

  Future<void> _submit() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final amount = CurrencyFormatter.parse(_amount.text)!;
      final old = widget.transaction;
      if (old == null) {
        await _provider.add(
          type: _type,
          amount: amount,
          categoryId: _categoryId!,
          date: _date,
          note: _note.text,
        );
      } else {
        await _provider.update(
          old,
          type: _type,
          amount: amount,
          categoryId: _categoryId!,
          date: _date,
          note: _note.text,
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan, coba lagi.')),
      );
      return;
    }
    if (!mounted) return;
    // Peringatan batas lebih penting daripada pesan berhasil.
    var message = 'Transaksi tersimpan.';
    if (_type == TransactionType.expense) {
      for (final limit in _provider.limits) {
        if (limit.category.id == _categoryId && limit.needsWarning) {
          message = limit.message;
        }
      }
    }
    // Peringatan batas tetap di bawah layar, selain itu cukup centang.
    if (message == 'Transaksi tersimpan.') {
      showSuccess(Overlay.of(context, rootOverlay: true), message);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
    Navigator.of(context).pop();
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

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transaction == null ? 'Tambah Transaksi' : 'Edit Transaksi',
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<TransactionType>(
                  segments: const [
                    ButtonSegment(
                      value: TransactionType.expense,
                      label: Text('Pengeluaran'),
                      icon: Icon(Icons.arrow_upward),
                    ),
                    ButtonSegment(
                      value: TransactionType.income,
                      label: Text('Pemasukan'),
                      icon: Icon(Icons.arrow_downward),
                    ),
                  ],
                  selected: {_type},
                  // Pembayaran tagihan selalu berupa pengeluaran.
                  onSelectionChanged: widget.transaction?.billId != null
                      ? null
                      : (value) => _changeType(value.first),
                ),
                gap,
                HeroCard(
                  child: TextFormField(
                    controller: _amount,
                    keyboardType: TextInputType.number,
                    inputFormatters: [RupiahInputFormatter()],
                    validator: _validateAmount,
                    cursorColor: Colors.white,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Nominal',
                      prefixText: 'Rp ',
                      // Selalu di atas supaya "Rp" terlihat sejak awal.
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      labelStyle: TextStyle(color: Colors.white),
                      floatingLabelStyle: TextStyle(color: Colors.white),
                      prefixStyle: TextStyle(
                        fontSize: 22,
                        color: Colors.white,
                      ),
                      errorStyle: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                    ),
                  ),
                ),
                gap,
                // Key per jenis supaya pilihan lama tidak terbawa.
                FormField<int>(
                  key: ValueKey(_type),
                  initialValue: _categoryId,
                  validator: (value) =>
                      value == null ? 'Pilih kategori' : null,
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kategori',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      CategoryGrid(
                        categories: _categories,
                        selected: field.value,
                        onSelected: (id) {
                          _categoryId = id;
                          field.didChange(id);
                        },
                      ),
                      if (field.hasError)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            field.errorText!,
                            style: TextStyle(color: AppColors.danger),
                          ),
                        ),
                    ],
                  ),
                ),
                gap,
                CustomInput(
                  label: 'Tanggal',
                  controller: _dateText,
                  readOnly: true,
                  onTap: _pickDate,
                ),
                gap,
                CustomInput(
                  label: 'Catatan (opsional)',
                  controller: _note,
                  maxLines: 2,
                ),
                const SizedBox(height: 24),
                CustomButton(
                  label: 'Simpan',
                  isLoading: _isSaving,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
