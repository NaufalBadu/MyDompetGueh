import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/transaction_type.dart';
import '../../../core/utils/category_emoji.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/emoji_tile.dart';
import '../models/transaction_model.dart';

/// Satu baris transaksi.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    required this.categoryName,
    this.onTap,
    this.subtitle,
    this.showDate = true,
    this.card = true,
    this.padding,
    this.margin = const EdgeInsets.symmetric(vertical: 4),
  });

  final TransactionModel transaction;
  final String categoryName;
  final VoidCallback? onTap;

  /// Dipakai kalau [showDate] false. Boleh null.
  final String? subtitle;
  final bool showDate;

  /// False kalau barisnya sudah berada di dalam kartu atau daftar polos.
  final bool card;
  final EdgeInsetsGeometry margin;

  /// Jarak kiri kanan baris. Null memakai bawaan sesuai [card].
  final double? padding;

  String get _date {
    final today = DateUtils.dateOnly(DateTime.now());
    final date = transaction.date;
    if (DateUtils.isSameDay(date, today)) return 'Hari ini';
    if (DateUtils.isSameDay(date, DateUtils.addDaysToDate(today, -1))) {
      return 'Kemarin';
    }
    return DateFormatter.pendek(date);
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final color = isIncome ? AppColors.success : AppColors.danger;

    final tile = ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(
        horizontal: padding ?? (card ? 12 : 0),
      ),
      leading: EmojiTile(categoryEmoji(categoryName)),
      title: Text(
        categoryName,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: showDate
          ? Text(_date)
          : subtitle == null
              ? null
              : Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis),
      // Nominal besar diperkecil, tidak mendesak nama kategori.
      trailing: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.4,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${isIncome ? '+' : '-'}'
            '${CurrencyFormatter.format(transaction.amount)}',
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );

    if (!card) return tile;
    return Card(
      margin: margin,
      clipBehavior: Clip.antiAlias,
      child: tile,
    );
  }
}
