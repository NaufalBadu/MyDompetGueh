import 'package:flutter/material.dart';

import '../../../core/widgets/hero_card.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_input.dart';
import '../../../core/widgets/form_body.dart';
import '../../online/screens/online_screen.dart';
import '../services/setup_service.dart';
import '../services/setup_validator.dart';

typedef SaveSetup = Future<void> Function({
  required String name,
  required int initialBalance,
  required DateTime startDate,
  required DateTime endDate,
  int? expectedIncome,
});

/// Pengaturan awal: nama, saldo, dan periode pertama.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, required this.nextPage, this.onSave});

  /// Halaman yang dibuka setelah data tersimpan.
  final Widget nextPage;

  /// Hanya diisi saat testing. Kalau null, disimpan ke database.
  final SaveSetup? onSave;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _balance = TextEditingController();
  final _income = TextEditingController();
  final _startText = TextEditingController();
  final _endText = TextEditingController();

  late final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _start = _today;
  DateTime? _end;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _startText.text = DateFormatter.panjang(_start);
  }

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    _income.dispose();
    _startText.dispose();
    _endText.dispose();
    super.dispose();
  }

  Future<void> _pickStart() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateUtils.addDaysToDate(_today, -365),
      lastDate: _today,
      helpText: 'Tanggal mulai periode',
    );
    if (picked == null || !mounted) return;

    setState(() => _start = picked);
    _startText.text = DateFormatter.panjang(picked);
    // Periksa ulang tanggal akhir terhadap tanggal mulai yang baru.
    if (_end != null) _formKey.currentState!.validate();
  }

  Future<void> _pickEnd() async {
    // Kiriman berikutnya harus setelah hari ini dan setelah tanggal mulai.
    final first = DateUtils.addDaysToDate(_today, 1);
    final last = DateUtils.addDaysToDate(_today, 366);
    final current = _end;
    final initial = current != null && !current.isBefore(first)
        ? current
        : DateUtils.addDaysToDate(_today, 30);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
      helpText: 'Tanggal kiriman berikutnya',
    );
    if (picked == null || !mounted) return;

    setState(() => _end = picked);
    _endText.text = DateFormatter.panjang(picked);
  }

  Future<void> _submit() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final save =
        widget.onSave ?? SetupService(DatabaseHelper.instance).save;
    try {
      await save(
        name: _name.text.trim(),
        initialBalance: CurrencyFormatter.parse(_balance.text)!,
        startDate: _start,
        endDate: _end!,
        expectedIncome: CurrencyFormatter.parse(_income.text),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan, coba lagi.')),
      );
      return;
    }
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => widget.nextPage),
    );
  }

  /// Untuk HP baru: masuk lalu ambil data dari server.
  void _openRestore() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OnlineScreen(
          onRestored: () => Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute<void>(builder: (_) => widget.nextPage),
            (_) => false,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);

    return Scaffold(
      body: Form(
        key: _formKey,
        child: FormBody(
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomButton(
                label: 'Mulai',
                isLoading: _isSaving,
                onPressed: _submit,
              ),
              TextButton(
                onPressed: _isSaving ? null : _openRestore,
                child: const Text('Sudah punya akun? Pulihkan data'),
              ),
            ],
          ),
          children: [
            const HeroCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kenalan dulu, yuk! 👋',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text('Isi sekali, lalu jatah harianmu dihitung.'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            CustomInput(
              label: 'Nama',
              controller: _name,
              validator: SetupValidator.name,
            ),
            gap,
            CustomInput(
              label: 'Saldo awal',
              controller: _balance,
              prefixText: 'Rp ',
              keyboardType: TextInputType.number,
              inputFormatters: [RupiahInputFormatter()],
              validator: SetupValidator.balance,
            ),
            gap,
            CustomInput(
              label: 'Tanggal mulai',
              controller: _startText,
              readOnly: true,
              onTap: _pickStart,
            ),
            gap,
            CustomInput(
              label: 'Tanggal kiriman berikutnya',
              controller: _endText,
              readOnly: true,
              onTap: _pickEnd,
              validator: (_) => SetupValidator.endDate(_start, _end),
            ),
            gap,
            CustomInput(
              label: 'Perkiraan kiriman (opsional)',
              controller: _income,
              prefixText: 'Rp ',
              keyboardType: TextInputType.number,
              inputFormatters: [RupiahInputFormatter()],
              validator: SetupValidator.expectedIncome,
            ),
          ],
        ),
      ),
    );
  }
}
