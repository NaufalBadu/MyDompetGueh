import 'package:flutter/material.dart';

import '../../../core/utils/date_formatter.dart';
import '../services/backup_service.dart';

/// Konfirmasi sebelum data diganti, untuk pulihkan dari file atau server.
Future<bool> confirmRestore(BuildContext context, BackupData data) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      scrollable: true,
      title: const Text('Pulihkan data?'),
      content: Text(
        'Cadangan ${DateFormatter.panjang(data.exportedAt)} berisi '
        '${data.transactionCount} transaksi. Semua data sekarang akan '
        'diganti.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(true),
          child: const Text('Pulihkan'),
        ),
      ],
    ),
  );
  return confirmed == true;
}
