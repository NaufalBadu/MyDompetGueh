import 'package:flutter/material.dart';

import '../../../core/widgets/pill_choice.dart';
import '../../../core/models/transaction_type.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/custom_button.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../services/transaction_filter.dart';

/// Lembar pilihan filter. Ditutup dengan hasil filter yang baru.
class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.provider, required this.initial});

  final TransactionProvider provider;
  final TransactionFilter initial;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late TransactionType? _type = widget.initial.type;
  // Kategori di filter lama bisa sudah dihapus.
  late int? _categoryId = widget.provider.allCategories
          .any((c) => c.id == widget.initial.categoryId)
      ? widget.initial.categoryId
      : null;
  // Periode di filter lama bisa hilang setelah data dipulihkan.
  late int? _periodId =
      widget.initial.periodId == TransactionFilter.allPeriods ||
              widget.provider.periods.any(
                (p) =>
                    p.id == widget.initial.periodId &&
                    p.id != widget.provider.period?.id,
              )
          ? widget.initial.periodId
          : null;
  late DateTimeRange? _range = widget.initial.from == null
      ? null
      : DateTimeRange(start: widget.initial.from!, end: widget.initial.to!);

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _range,
      firstDate: DateTime(2020),
      lastDate: DateUtils.dateOnly(DateTime.now()),
      helpText: 'Rentang tanggal',
    );
    if (picked == null || !mounted) return;
    setState(() => _range = picked);
  }

  void _apply() {
    Navigator.of(context).pop(
      TransactionFilter(
        type: _type,
        categoryId: _categoryId,
        from: _range?.start,
        to: _range?.end,
        periodId: _periodId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    final activeId = widget.provider.period?.id;
    final categories = widget.provider.allCategories
        .where((c) => _type == null || c.type == _type);
    final range = _range;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Filter', style: Theme.of(context).textTheme.titleLarge),
            gap,
            _label('Jenis'),
            Wrap(
              spacing: 8,
              children: [
                for (final (label, type) in const [
                  ('Semua', null),
                  ('Masuk', TransactionType.income),
                  ('Keluar', TransactionType.expense),
                ])
                  PillChoice(
                    label: label,
                    selected: _type == type,
                    onTap: () {
                      // Kategori lama bisa berbeda jenis.
                      if (_type == type) return;
                      setState(() {
                        _type = type;
                        _categoryId = null;
                      });
                    },
                  ),
              ],
            ),
            gap,
            _label('Kategori'),
            DropdownButtonFormField<int?>(
              key: ValueKey(_type),
              initialValue: _categoryId,
              isExpanded: true,
              items: [
                const DropdownMenuItem(child: Text('Semua kategori')),
                for (final category in categories)
                  DropdownMenuItem(
                    value: category.id,
                    child: Text(
                      // "Lainnya" ada di dua jenis.
                      _type == null && category.type == TransactionType.income
                          ? '${category.name} (masuk)'
                          : category.name,
                    ),
                  ),
              ],
              onChanged: (value) => _categoryId = value,
            ),
            gap,
            _label('Rentang tanggal'),
            OutlinedButton.icon(
              onPressed: _pickRange,
              icon: const Icon(Icons.calendar_month),
              label: Text(
                range == null
                    ? 'Pilih tanggal'
                    : '${DateFormatter.pendek(range.start)} - '
                        '${DateFormatter.pendek(range.end)}',
              ),
            ),
            if (range != null)
              TextButton(
                onPressed: () => setState(() => _range = null),
                child: const Text('Hapus rentang tanggal'),
              ),
            gap,
            _label('Periode'),
            DropdownButtonFormField<int?>(
              initialValue: _periodId,
              isExpanded: true,
              items: [
                const DropdownMenuItem(child: Text('Periode berjalan')),
                const DropdownMenuItem(
                  value: TransactionFilter.allPeriods,
                  child: Text('Semua periode'),
                ),
                for (final period in widget.provider.periods)
                  if (period.id != activeId)
                    DropdownMenuItem(
                      value: period.id,
                      child: Text(
                        '${DateFormatter.pendek(period.startDate)} - '
                        '${DateFormatter.pendek(period.expectedEndDate)}',
                      ),
                    ),
              ],
              onChanged: (value) => _periodId = value,
            ),
            gap,
            const SizedBox(height: 24),
            CustomButton(label: 'Terapkan', onPressed: _apply),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(const TransactionFilter()),
              child: const Text('Reset filter'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      );
}
