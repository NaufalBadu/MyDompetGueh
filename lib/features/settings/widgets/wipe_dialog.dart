import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Konfirmasi kedua: pengguna harus mengetik kata kuncinya.
class WipeDialog extends StatefulWidget {
  const WipeDialog({super.key});

  static const keyword = 'HAPUS';

  @override
  State<WipeDialog> createState() => _WipeDialogState();
}

class _WipeDialogState extends State<WipeDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final matches = _text.text.trim().toUpperCase() == WipeDialog.keyword;

    return AlertDialog(
      title: const Text('Konfirmasi terakhir'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Ketik ${WipeDialog.keyword} untuk melanjutkan.'),
          const SizedBox(height: 12),
          TextField(
            controller: _text,
            autocorrect: false,
            textCapitalization: TextCapitalization.characters,
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: matches ? () => Navigator.of(context).pop(true) : null,
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          child: const Text('Hapus semua'),
        ),
      ],
    );
  }
}
