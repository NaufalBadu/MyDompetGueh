import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/hero_card.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/models/transaction_type.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_input.dart';
import '../../bills/providers/bill_provider.dart';
import '../../transactions/providers/transaction_provider.dart';

/// Menutup periode berjalan dan memulai periode baru mulai hari ini.
class NewPeriodScreen extends StatefulWidget {
  const NewPeriodScreen({super.key});

  @override
  State<NewPeriodScreen> createState() => _NewPeriodScreenState();
}

class _NewPeriodScreenState extends State<NewPeriodScreen> {
  final _formKey = GlobalKey<FormState>();
  final _income = TextEditingController();
  final _expected = TextEditingController();
  final _endText = TextEditingController();

  late final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late final int _oldBalance;

  /// Pemasukan yang sudah dicatat hari ini, mungkin itu kirimannya.
  late final int _incomeToday;
  DateTime? _end;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final provider = context.read<TransactionProvider>();
    _oldBalance = provider.balance ?? 0;
    _incomeToday = provider.transactions
        .where(
          (t) =>
              t.type == TransactionType.income &&
              DateUtils.isSameDay(t.date, _today),
        )
        .fold(0, (total, t) => total + t.amount);

    // Tidak diisi otomatis kalau bisa jadi sudah dicatat.
    final expected = provider.period?.expectedIncome;
    if (expected != null && _incomeToday == 0) {
      _income.text = CurrencyFormatter.formatAngka(expected);
    }
  }

  @override
  void dispose() {
    _income.dispose();
    _expected.dispose();
    _endText.dispose();
    super.dispose();
  }

  int get _incomeValue => CurrencyFormatter.parse(_income.text) ?? 0;

  Future<void> _pickEnd() async {
    final first = DateUtils.addDaysToDate(_today, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: _end ?? DateUtils.addDaysToDate(_today, 30),
      firstDate: first,
      lastDate: DateUtils.addDaysToDate(_today, 366),
      helpText: 'Tanggal kiriman berikutnya',
    );
    if (picked == null || !mounted) return;

    setState(() => _end = picked);
    _endText.text = DateFormatter.panjang(picked);
  }

  Future<void> _submit() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    final total = CurrencyFormatter.format(_oldBalance + _incomeValue);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Mulai periode baru?'),
        content: Text(
          'Saldo awal periode baru $total. Periode sekarang ditutup dan '
          'transaksinya tidak bisa diubah lagi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Mulai'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final transactions = context.read<TransactionProvider>();
    final bills = context.read<BillProvider>();
    setState(() => _isSaving = true);
    try {
      await transactions.startNewPeriod(
        income: _incomeValue,
        endDate: _end!,
        expectedIncome: CurrencyFormatter.parse(_expected.text),
      );
      // Tagihan yang belum dibayar sudah pindah ke periode baru.
      await bills.load();
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan, coba lagi.')),
      );
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const gap = SizedBox(height: 16);
    final muted = TextStyle(color: AppColors.textSecondary);

    return Scaffold(
      appBar: AppBar(title: const Text('Periode Baru')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HeroCard(
                  child: HeroAmount(
                    label: 'Sisa saldo periode ini',
                    value: CurrencyFormatter.format(_oldBalance),
                  ),
                ),
                gap,
                if (_incomeToday > 0) ...[
                  Text(
                    'Hari ini sudah ada pemasukan '
                    '${CurrencyFormatter.format(_incomeToday)}. Kalau itu '
                    'kirimanmu, isi 0 supaya tidak terhitung dua kali.',
                    style: TextStyle(color: AppColors.warning),
                  ),
                  gap,
                ],
                CustomInput(
                  label: 'Kiriman yang belum dicatat',
                  controller: _income,
                  prefixText: 'Rp ',
                  keyboardType: TextInputType.number,
                  inputFormatters: [RupiahInputFormatter()],
                  validator: (value) => (value ?? '').isEmpty
                      ? 'Isi nominal, atau 0 kalau sudah dicatat'
                      : null,
                ),
                gap,
                CustomInput(
                  label: 'Tanggal kiriman berikutnya',
                  controller: _endText,
                  readOnly: true,
                  onTap: _pickEnd,
                  validator: (_) => _end == null
                      ? 'Tanggal kiriman berikutnya wajib diisi'
                      : null,
                ),
                gap,
                CustomInput(
                  label: 'Perkiraan kiriman berikutnya (opsional)',
                  controller: _expected,
                  prefixText: 'Rp ',
                  keyboardType: TextInputType.number,
                  inputFormatters: [RupiahInputFormatter()],
                ),
                gap,
                ListenableBuilder(
                  listenable: _income,
                  builder: (_, _) => Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.softPeach,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Saldo awal baru '
                      '${CurrencyFormatter.format(_oldBalance + _incomeValue)}',
                      style: text.titleMedium,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tagihan yang belum dibayar ikut pindah ke periode baru.',
                  style: muted,
                ),
                const SizedBox(height: 24),
                CustomButton(
                  label: 'Mulai periode baru',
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
