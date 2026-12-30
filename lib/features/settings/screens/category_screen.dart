import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/category_emoji.dart';
import '../../../core/widgets/emoji_tile.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/models/transaction_type.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/hex_color.dart';
import '../../transactions/models/category_model.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../widgets/category_dialog.dart';
import '../widgets/limit_dialog.dart';

/// Tambah, ubah, dan hapus kategori.
class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  TransactionType _type = TransactionType.expense;

  Future<void> _openForm([CategoryModel? category]) async {
    final provider = context.read<TransactionProvider>();
    final type = category?.type ?? _type;
    final result = await showDialog<({String name, String color})>(
      context: context,
      builder: (_) => CategoryDialog(
        title: category == null ? 'Kategori baru' : 'Ubah kategori',
        initialName: category?.name ?? '',
        initialColor: category?.color,
        takenNames: {
          for (final other in provider.allCategories)
            if (other.type == type && other.id != category?.id)
              other.name.toLowerCase(),
        },
      ),
    );
    if (result == null) return;

    await _run(
      () => category == null
          ? provider.addCategory(
              name: result.name,
              color: result.color,
              type: type,
            )
          : provider.updateCategory(
              category,
              name: result.name,
              color: result.color,
            ),
    );
  }

  Future<void> _setLimit(CategoryModel category) async {
    final provider = context.read<TransactionProvider>();
    final result = await showDialog<int>(
      context: context,
      builder: (_) => LimitDialog(
        name: category.name,
        initial: category.budgetLimit,
      ),
    );
    if (result == null) return;
    await _run(
      () => provider.setCategoryLimit(category.id!, result == 0 ? null : result),
    );
  }

  String _subtitle(TransactionProvider provider, CategoryModel category) {
    final usage = category.isDefault
        ? 'Bawaan'
        : 'Dipakai ${provider.categoryUsage(category.id!)} transaksi';
    final limit = category.budgetLimit;
    return limit == null
        ? usage
        : '$usage\nBatas ${CurrencyFormatter.format(limit)}';
  }

  Future<void> _delete(CategoryModel category) async {
    final provider = context.read<TransactionProvider>();
    final usage = provider.categoryUsage(category.id!);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: Text(usage > 0 ? 'Tidak bisa dihapus' : 'Hapus kategori?'),
        content: Text(
          usage > 0
              ? '"${category.name}" masih dipakai $usage transaksi.'
              : '"${category.name}" akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(usage > 0 ? 'Mengerti' : 'Batal'),
          ),
          if (usage == 0)
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(true),
              child: Text(
                'Hapus',
                style: TextStyle(color: AppColors.danger),
              ),
            ),
        ],
      ),
    );
    if (confirmed != true) return;

    await _run(() => provider.deleteCategory(category.id!));
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan, coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final categories =
        provider.allCategories.where((c) => c.type == _type).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola kategori')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: ListView(
        // Ruang bawah supaya baris terakhir tidak tertutup tombol.
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          SegmentedButton<TransactionType>(
            segments: const [
              ButtonSegment(
                value: TransactionType.expense,
                label: Text('Pengeluaran'),
              ),
              ButtonSegment(
                value: TransactionType.income,
                label: Text('Pemasukan'),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (value) =>
                setState(() => _type = value.first),
          ),
          const SizedBox(height: 8),
          for (final category in categories)
            Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: EmojiTile(
                  categoryEmoji(category.name),
                  color: hexColor(category.color).withValues(alpha: 0.18),
                ),
                title: Text(category.name),
                subtitle: Text(_subtitle(provider, category)),
                onTap: category.isDefault ? null : () => _openForm(category),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (category.type == TransactionType.expense)
                      IconButton(
                        tooltip: 'Atur batas',
                        onPressed: () => _setLimit(category),
                        icon: Icon(
                          Icons.speed,
                          color: category.budgetLimit == null
                              ? null
                              : AppColors.primary,
                        ),
                      ),
                    if (category.isDefault)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Icon(Icons.lock_outline),
                      )
                    else
                      IconButton(
                        tooltip: 'Hapus kategori',
                        onPressed: () => _delete(category),
                        icon: const Icon(Icons.delete_outline),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
